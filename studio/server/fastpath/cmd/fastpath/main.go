package main

import (
	"encoding/json"
	"flag"
	"log"
	"net"
	"net/http"
	"sync"
	"sync/atomic"
	"time"

	"moongodot/fastpath"
)

type stats struct {
	Packets uint64
	Bytes   uint64
	Hello   uint64
	Data    uint64
	Ping    uint64
	Sessions uint64
}

func main() {
	listen := flag.String("listen", ":7351", "UDP listen address")
	statsAddr := flag.String("stats", ":7352", "HTTP stats address")
	noAuth := flag.Bool("no-auth", true, "accept any hello token without verification")
	flag.Parse()

	conn, err := net.ListenUDP("udp", &net.UDPAddr{Port: 7351})
	if err != nil {
		log.Fatal(err)
	}
	if *listen != ":7351" {
		conn.Close()
		addr, resolveErr := net.ResolveUDPAddr("udp", *listen)
		if resolveErr != nil {
			log.Fatal(resolveErr)
		}
		conn, err = net.ListenUDP("udp", addr)
		if err != nil {
			log.Fatal(err)
		}
	}
	conn.SetReadBuffer(4 << 20)
	conn.SetWriteBuffer(4 << 20)
	defer conn.Close()

	var mu sync.RWMutex
	sessions := make(map[uint64]*net.UDPAddr)
	matches := make(map[string]map[uint64]bool)
	var nextSession atomic.Uint64
	var s stats

	http.HandleFunc("/stats", func(w http.ResponseWriter, r *http.Request) {
		mu.RLock()
		s.Sessions = uint64(len(sessions))
		mu.RUnlock()
		w.Header().Set("Content-Type", "application/json")
		_ = json.NewEncoder(w).Encode(s)
	})
	go func() {
		if err := http.ListenAndServe(*statsAddr, nil); err != nil {
			log.Println("stats server:", err)
		}
	}()

	go func() {
		ticker := time.NewTicker(5 * time.Second)
		defer ticker.Stop()
		for range ticker.C {
			mu.RLock()
			count := len(sessions)
			mu.RUnlock()
			log.Printf("packets=%d data=%d bytes=%d sessions=%d", s.Packets, s.Data, s.Bytes, count)
		}
	}()

	buf := make([]byte, 65535)
	for {
		n, addr, err := conn.ReadFromUDP(buf)
		if err != nil {
			log.Println("read:", err)
			continue
		}
		atomic.AddUint64(&s.Packets, 1)
		atomic.AddUint64(&s.Bytes, uint64(n))
		packet := buf[:n]
		if len(packet) < 3 || packet[0] != fastpath.Magic || packet[1] != fastpath.Version {
			continue
		}
		switch packet[2] {
		case fastpath.TypeHello:
			token, parseErr := fastpath.ParseHello(packet)
			if parseErr != nil {
				continue
			}
			if *noAuth && token == "" {
				continue
			}
			id := nextSession.Add(1)
			mu.Lock()
			sessions[id] = addr
			mu.Unlock()
			_, _ = conn.WriteToUDP(fastpath.BuildAck(id), addr)
			atomic.AddUint64(&s.Hello, 1)
		case fastpath.TypePing:
			ts, parseErr := fastpath.ParsePing(packet)
			if parseErr != nil {
				continue
			}
			_, _ = conn.WriteToUDP(fastpath.BuildPing(ts), addr)
			atomic.AddUint64(&s.Ping, 1)
		case fastpath.TypeData:
			data, parseErr := fastpath.ParseData(packet)
			if parseErr != nil {
				continue
			}
			_, _ = conn.WriteToUDP(packet, addr)
			mu.Lock()
			peers := matches[data.MatchID]
			if peers == nil {
				peers = make(map[uint64]bool)
				matches[data.MatchID] = peers
			}
			peers[data.Session] = true
			for peerID := range peers {
				if peerID == data.Session {
					continue
				}
				if peerAddr, ok := sessions[peerID]; ok {
					_, _ = conn.WriteToUDP(fastpath.BuildData(peerID, data.MatchID, data.Op, data.Seq, data.Flags, data.Payload), peerAddr)
				}
			}
			mu.Unlock()
			atomic.AddUint64(&s.Data, 1)
		}
	}
}
