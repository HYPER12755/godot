package fastpath

import (
	"encoding/binary"
	"errors"
)

const (
	Magic      byte = 0x47
	Version    byte = 1
	TypeHello  byte = 1
	TypeAck    byte = 2
	TypeData   byte = 3
	TypePing   byte = 4
	MaxPayload      = 65535
)

type DataPacket struct {
	Session uint64
	MatchID string
	Op      int32
	Seq     uint32
	Flags   byte
	Payload []byte
}

func BuildHello(token string) []byte {
	tokenBytes := []byte(token)
	out := make([]byte, 5+len(tokenBytes))
	out[0], out[1], out[2] = Magic, Version, TypeHello
	binary.LittleEndian.PutUint16(out[3:5], uint16(len(tokenBytes)))
	copy(out[5:], tokenBytes)
	return out
}

func ParseHello(p []byte) (string, error) {
	if len(p) < 5 || p[0] != Magic || p[1] != Version || p[2] != TypeHello {
		return "", errors.New("bad hello header")
	}
	n := int(binary.LittleEndian.Uint16(p[3:5]))
	if len(p) < 5+n {
		return "", errors.New("short hello")
	}
	return string(p[5 : 5+n]), nil
}

func BuildAck(session uint64) []byte {
	out := make([]byte, 11)
	out[0], out[1], out[2] = Magic, Version, TypeAck
	binary.LittleEndian.PutUint64(out[3:11], session)
	return out
}

func ParseAck(p []byte) (uint64, error) {
	if len(p) < 11 || p[0] != Magic || p[1] != Version || p[2] != TypeAck {
		return 0, errors.New("bad ack")
	}
	return binary.LittleEndian.Uint64(p[3:11]), nil
}

func BuildData(session uint64, matchID string, op int32, seq uint32, flags byte, payload []byte) []byte {
	matchBytes := []byte(matchID)
	out := make([]byte, 23+len(matchBytes)+len(payload))
	out[0], out[1], out[2] = Magic, Version, TypeData
	binary.LittleEndian.PutUint64(out[3:11], session)
	binary.LittleEndian.PutUint32(out[11:15], uint32(op))
	binary.LittleEndian.PutUint32(out[15:19], seq)
	out[19] = flags
	out[20] = byte(len(matchBytes))
	copy(out[21:], matchBytes)
	pos := 21 + len(matchBytes)
	binary.LittleEndian.PutUint16(out[pos:pos+2], uint16(len(payload)))
	copy(out[pos+2:], payload)
	return out
}

func ParseData(p []byte) (DataPacket, error) {
	var out DataPacket
	if len(p) < 23 || p[0] != Magic || p[1] != Version || p[2] != TypeData {
		return out, errors.New("bad data header")
	}
	out.Session = binary.LittleEndian.Uint64(p[3:11])
	out.Op = int32(binary.LittleEndian.Uint32(p[11:15]))
	out.Seq = binary.LittleEndian.Uint32(p[15:19])
	out.Flags = p[19]
	matchLen := int(p[20])
	if len(p) < 23+matchLen {
		return out, errors.New("short match id")
	}
	out.MatchID = string(p[21 : 21+matchLen])
	pos := 21 + matchLen
	payloadLen := int(binary.LittleEndian.Uint16(p[pos : pos+2]))
	pos += 2
	if len(p) < pos+payloadLen {
		return out, errors.New("short payload")
	}
	out.Payload = p[pos : pos+payloadLen]
	return out, nil
}

func BuildPing(ts uint64) []byte {
	out := make([]byte, 11)
	out[0], out[1], out[2] = Magic, Version, TypePing
	binary.LittleEndian.PutUint64(out[3:11], ts)
	return out
}

func ParsePing(p []byte) (uint64, error) {
	if len(p) < 11 || p[0] != Magic || p[1] != Version || p[2] != TypePing {
		return 0, errors.New("bad ping")
	}
	return binary.LittleEndian.Uint64(p[3:11]), nil
}
