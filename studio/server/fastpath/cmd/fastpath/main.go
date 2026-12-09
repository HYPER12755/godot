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
	Packets  uint64
	Bytes    uint64
	OutBytes uint64
	Hello    uint64
	Data     uint64
	Ping     uint64
	Delta    uint64
	Sessions uint64
}

type stateEntry struct {
	version uint16
	payload []byte
}

func main() {
	listen := flag.String("listen", ":7351", "UDP listen address")
	statsAddr := flag.String("stats", ":7352", "HTTP stats address")
	noAuth := flag.Bool("no-auth", true, "accept any hello token without verification")
	workers := flag.Int("workers", 1, "receive workers sharing the UDP socket")
	flag.Parse()

	addr, err := net.ResolveUDPAddr("udp", *listen)
	if err != nil {
		log.Fatal(err)
	}
	conn, err := net.ListenUDP("udp", addr)
	if err != nil {
		log.Fatal(err)
	}
	_ = conn.SetReadBuffer(8 << 20)
	_ = conn.SetWriteBuffer(8 << 20)
	defer conn.Close()

	var mu sync.RWMutex
	sessions := make(map[uint64]*net.UDPAddr)
	matches := make(map[string]map[uint64]bool)
	states := make(map[uint64]map[string]map[int32]*stateEntry)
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
			log.Printf("packets=%d data=%d delta=%d bytes=%d sessions=%d", s.Packets, s.Data, s.Delta, s.Bytes, count)
		}
	}()

	handle := func(packet []byte, remote *net.UDPAddr, buf []byte) {
		atomic.AddUint64(&s.Packets, 1)
		atomic.AddUint64(&s.Bytes, uint64(len(packet)))
		if len(packet) < 3 || packet[0] != fastpath.Magic || packet[1] != fastpath.Version {
			return
		}
		switch packet[2] {
		case fastpath.TypeHello:
			token, parseErr := fastpath.ParseHello(packet)
			if parseErr != nil || (*noAuth && token == "") {
				return
			}
			id := nextSession.Add(1)
			mu.Lock()
			sessions[id] = remote
			mu.Unlock()
			ack := buf[:11]
			ack[0], ack[1], ack[2] = fastpath.Magic, fastpath.Version, fastpath.TypeAck
			binaryPutU64(ack[3:11], id)
			atomic.AddUint64(&s.OutBytes, uint64(len(ack)))
			_, _ = conn.WriteToUDP(ack, remote)
			atomic.AddUint64(&s.Hello, 1)
		case fastpath.TypePing:
			ts, parseErr := fastpath.ParsePing(packet)
			if parseErr != nil {
				return
			}
			pong := buf[:11]
			pong[0], pong[1], pong[2] = fastpath.Magic, fastpath.Version, fastpath.TypePing
			binaryPutU64(pong[3:11], ts)
			atomic.AddUint64(&s.OutBytes, uint64(len(pong)))
			_, _ = conn.WriteToUDP(pong, remote)
			atomic.AddUint64(&s.Ping, 1)
		case fastpath.TypeData:
			data, parseErr := fastpath.ParseData(packet)
			if parseErr != nil {
				return
			}
			response := packet
			if data.Flags&fastpath.FlagDelta != 0 {
				mu.Lock()
				byMatch := states[data.Session]
				if byMatch == nil {
					byMatch = make(map[string]map[int32]*stateEntry)
					states[data.Session] = byMatch
				}
				byOp := byMatch[data.MatchID]
				if byOp == nil {
					byOp = make(map[int32]*stateEntry)
					byMatch[data.MatchID] = byOp
				}
				entry := byOp[data.Op]
				if entry == nil {
					entry = &stateEntry{version: 1, payload: append([]byte(nil), data.Payload...)}
					byOp[data.Op] = entry
					response = fastpath.BuildData(data.Session, data.MatchID, data.Op, data.Seq, data.Flags&^fastpath.FlagDelta, data.Payload)
				} else {
					delta := fastpath.BuildDelta(entry.payload, data.Payload, entry.version+1)
					entry.version++
					entry.payload = append([]byte(nil), data.Payload...)
					response = fastpath.BuildData(data.Session, data.MatchID, data.Op, data.Seq, data.Flags, delta)
					atomic.AddUint64(&s.Delta, 1)
				}
				mu.Unlock()
			}
			atomic.AddUint64(&s.OutBytes, uint64(len(response)))
			_, _ = conn.WriteToUDP(response, remote)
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
					broadcast := fastpath.BuildData(peerID, data.MatchID, data.Op, data.Seq, data.Flags&^fastpath.FlagDelta, data.Payload)
					atomic.AddUint64(&s.OutBytes, uint64(len(broadcast)))
					_, _ = conn.WriteToUDP(broadcast, peerAddr)
				}
			}
			mu.Unlock()
			atomic.AddUint64(&s.Data, 1)
		}
	}

	for i := 0; i < *workers; i++ {
		go func() {
			buf := make([]byte, 65535)
			scratch := make([]byte, 65535)
			for {
				n, remote, readErr := conn.ReadFromUDP(buf)
				if readErr != nil {
					log.Println("read:", readErr)
					continue
				}
				handle(buf[:n], remote, scratch)
			}
		}()
	}
	select {}
}

func binaryPutU64(out []byte, value uint64) {
	for i := 0; i < 8; i++ {
		out[i] = byte(value >> (8 * i))
	}
}
