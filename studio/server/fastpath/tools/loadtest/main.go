package main

import (
	"encoding/json"
	"flag"
	"fmt"
	"net"
	"os"
	"sort"
	"sync"
	"time"

	"moongodot/fastpath"
)

type result struct {
	RTT    time.Duration
	Errors int
}

type summary struct {
	Messages int           `json:"messages"`
	Errors   int           `json:"errors"`
	Rate     float64       `json:"msgs_per_sec"`
	P50      time.Duration `json:"p50"`
	P95      time.Duration `json:"p95"`
	P99      time.Duration `json:"p99"`
	Max      time.Duration `json:"max"`
}

func main() {
	addrFlag := flag.String("addr", "127.0.0.1:7351", "fastpath server")
	messages := flag.Int("messages", 2000, "messages per worker")
	workers := flag.Int("workers", 4, "concurrent workers")
	payloadSize := flag.Int("payload", 64, "payload bytes")
	matchID := flag.String("match", "bench-match", "match id")
	delta := flag.Bool("delta", false, "request delta-compressed echoes")
	mutate := flag.Int("mutate", 0, "bytes changed per message")
	flag.Parse()

	addr, err := net.ResolveUDPAddr("udp", *addrFlag)
	if err != nil {
		panic(err)
	}
	payload := make([]byte, *payloadSize)
	for i := range payload {
		payload[i] = byte(i)
	}

	results := make(chan result, *workers**messages)
	var wg sync.WaitGroup
	start := time.Now()
	for w := 0; w < *workers; w++ {
		wg.Add(1)
		go func(worker int) {
			defer wg.Done()
			workerMatch := fmt.Sprintf("%s-%d", *matchID, worker)
			conn, dialErr := net.DialUDP("udp", nil, addr)
			if dialErr != nil {
				results <- result{Errors: *messages}
				return
			}
			defer conn.Close()
			_ = conn.SetDeadline(time.Now().Add(60 * time.Second))
			if _, err := conn.Write(fastpath.BuildHello(fmt.Sprintf("bench-%d", worker))); err != nil {
				results <- result{Errors: *messages}
				return
			}
			buf := make([]byte, 65535)
			n, _, readErr := conn.ReadFromUDP(buf)
			if readErr != nil {
				results <- result{Errors: *messages}
				return
			}
			session, parseErr := fastpath.ParseAck(buf[:n])
			if parseErr != nil {
				results <- result{Errors: *messages}
				return
			}
			workerPayload := append([]byte(nil), payload...)
			baseline := []byte(nil)
			errs := 0
			for i := 0; i < *messages; i++ {
				seq := uint32(i + 1)
				for m := 0; m < *mutate; m++ {
					idx := (int(seq) * (m + 7)) % len(workerPayload)
					workerPayload[idx] = byte(seq >> (8 * (m % 4)))
				}
				flags := byte(0)
				if *delta {
					flags |= fastpath.FlagDelta
				}
				begin := time.Now()
				if _, err := conn.Write(fastpath.BuildData(session, workerMatch, 1, seq, flags, workerPayload)); err != nil {
					errs++
					continue
				}
				n, _, err := conn.ReadFromUDP(buf)
				if err != nil {
					errs++
					continue
				}
				response, err := fastpath.ParseData(buf[:n])
				if err != nil || response.Seq != seq {
					errs++
					continue
				}
				if response.Flags&fastpath.FlagDelta != 0 {
					rebuilt, _, applyErr := fastpath.ApplyDelta(baseline, response.Payload)
					if applyErr != nil || string(rebuilt) != string(workerPayload) {
						errs++
						continue
					}
					baseline = rebuilt
				} else {
					baseline = append(baseline[:0], response.Payload...)
					if string(baseline) != string(workerPayload) {
						errs++
						continue
					}
				}
				results <- result{RTT: time.Since(begin)}
			}
			if errs > 0 {
				results <- result{Errors: errs}
			}
		}(w)
	}
	wg.Wait()
	close(results)

	elapsed := time.Since(start)
	latencies := make([]time.Duration, 0, *workers**messages)
	errs := 0
	for r := range results {
		errs += r.Errors
		if r.RTT > 0 {
			latencies = append(latencies, r.RTT)
		}
	}
	sort.Slice(latencies, func(i, j int) bool { return latencies[i] < latencies[j] })
	pick := func(q float64) time.Duration {
		if len(latencies) == 0 {
			return 0
		}
		idx := int(float64(len(latencies)-1) * q)
		return latencies[idx]
	}
	out := summary{
		Messages: len(latencies),
		Errors:   errs,
		Rate:     float64(len(latencies)) / elapsed.Seconds(),
		P50:      pick(0.50),
		P95:      pick(0.95),
		P99:      pick(0.99),
	}
	if len(latencies) > 0 {
		out.Max = latencies[len(latencies)-1]
	}
	encoder := json.NewEncoder(os.Stdout)
	_ = encoder.Encode(out)
}
