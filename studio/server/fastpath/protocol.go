package fastpath

import (
	"encoding/binary"
	"errors"
)

const (
	Magic        byte = 0x47
	Version      byte = 1
	TypeHello    byte = 1
	TypeAck      byte = 2
	TypeData     byte = 3
	TypePing     byte = 4
	FlagReliable byte = 1 << 0
	FlagDelta    byte = 1 << 1
	MaxPayload        = 65535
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

func BuildDelta(old, current []byte, version uint16) []byte {
	out := make([]byte, 4)
	binary.LittleEndian.PutUint16(out[0:2], version)
	changes := 0
	for i := 0; i < len(current) && i < len(old); i++ {
		if old[i] != current[i] {
			changes++
		}
	}
	if len(current) > len(old) {
		changes++
	}
	binary.LittleEndian.PutUint16(out[2:4], uint16(changes))
	for i := 0; i < len(current) && i < len(old); i++ {
		if old[i] != current[i] {
			entry := make([]byte, 4)
			binary.LittleEndian.PutUint16(entry[0:2], uint16(i))
			binary.LittleEndian.PutUint16(entry[2:4], 1)
			out = append(out, entry...)
			out = append(out, current[i])
		}
	}
	if len(current) > len(old) {
		entry := make([]byte, 4)
		binary.LittleEndian.PutUint16(entry[0:2], uint16(len(old)))
		binary.LittleEndian.PutUint16(entry[2:4], uint16(len(current)-len(old)))
		out = append(out, entry...)
		out = append(out, current[len(old):]...)
	}
	return out
}

func ApplyDelta(base []byte, delta []byte) ([]byte, uint16, error) {
	if len(delta) < 4 {
		return nil, 0, errors.New("short delta")
	}
	version := binary.LittleEndian.Uint16(delta[0:2])
	count := int(binary.LittleEndian.Uint16(delta[2:4]))
	out := append([]byte(nil), base...)
	pos := 4
	for i := 0; i < count; i++ {
		if len(delta) < pos+4 {
			return nil, 0, errors.New("short delta entry")
		}
		offset := int(binary.LittleEndian.Uint16(delta[pos : pos+2]))
		length := int(binary.LittleEndian.Uint16(delta[pos+2 : pos+4]))
		pos += 4
		if len(delta) < pos+length {
			return nil, 0, errors.New("short delta bytes")
		}
		for offset+length > len(out) {
			out = append(out, 0)
		}
		copy(out[offset:], delta[pos:pos+length])
		pos += length
	}
	return out, version, nil
}
