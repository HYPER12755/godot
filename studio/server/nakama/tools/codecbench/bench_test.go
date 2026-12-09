package codecbench

import (
	"strings"
	"testing"

	"github.com/heroiclabs/nakama-common/rtapi"
	"google.golang.org/protobuf/encoding/protojson"
	"google.golang.org/protobuf/proto"
)

var sink []byte
var sinkEnvelope *rtapi.Envelope

func envelope(payloadSize int) *rtapi.Envelope {
	return &rtapi.Envelope{
		Cid: "1",
		Message: &rtapi.Envelope_StreamData{
			StreamData: &rtapi.StreamData{
				Stream:   &rtapi.Stream{Mode: 6, Subject: "match-1", Label: "realtime"},
				Data:     strings.Repeat("x", payloadSize),
				Reliable: false,
			},
		},
	}
}

func BenchmarkJSONMarshal(b *testing.B) {
	msg := envelope(256)
	m := &protojson.MarshalOptions{}
	b.SetBytes(int64(256))
	b.ReportAllocs()
	for i := 0; i < b.N; i++ {
		out, err := m.Marshal(msg)
		if err != nil {
			b.Fatal(err)
		}
		sink = out
	}
}

func BenchmarkProtoMarshal(b *testing.B) {
	msg := envelope(256)
	b.SetBytes(int64(256))
	b.ReportAllocs()
	for i := 0; i < b.N; i++ {
		out, err := proto.Marshal(msg)
		if err != nil {
			b.Fatal(err)
		}
		sink = out
	}
}

func BenchmarkJSONRoundTrip(b *testing.B) {
	msg := envelope(256)
	m := &protojson.MarshalOptions{}
	u := &protojson.UnmarshalOptions{}
	b.SetBytes(int64(256))
	b.ReportAllocs()
	for i := 0; i < b.N; i++ {
		raw, err := m.Marshal(msg)
		if err != nil {
			b.Fatal(err)
		}
		decoded := &rtapi.Envelope{}
		if err := u.Unmarshal(raw, decoded); err != nil {
			b.Fatal(err)
		}
		sinkEnvelope = decoded
	}
}

func BenchmarkProtoRoundTrip(b *testing.B) {
	msg := envelope(256)
	b.SetBytes(int64(256))
	b.ReportAllocs()
	for i := 0; i < b.N; i++ {
		raw, err := proto.Marshal(msg)
		if err != nil {
			b.Fatal(err)
		}
		decoded := &rtapi.Envelope{}
		if err := proto.Unmarshal(raw, decoded); err != nil {
			b.Fatal(err)
		}
		sinkEnvelope = decoded
	}
}
