// Rosetta Code: Variable-length quantity - https://rosettacode.org/wiki/Variable-length_quantity
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The RC version used binary.PutVarint (zigzag signed); this one uses PutUvarint, the plain 7-bit-group form.
package main

import (
	"encoding/binary"
	"fmt"
	"strings"
)

// Printing for the shared output: octets as groups of eight bits joined by '_'.
func binString(x uint64) string {
	n := 1
	for n < 8 && x>>(8*uint(n)) != 0 {
		n++
	}
	parts := make([]string, 0, n)
	for i := n - 1; i >= 0; i-- {
		parts = append(parts, fmt.Sprintf("%08b", (x>>(8*uint(i)))&255))
	}
	return strings.Join(parts, "_")
}

// PutUvarint writes the least significant group first with the flag on all but the last octet; the shared
// output shows the most significant group first with the flag on all but the first, i.e. the octets reversed.
func vlqString(v []byte) string {
	parts := make([]string, 0, len(v))
	for i := len(v) - 1; i >= 0; i-- {
		parts = append(parts, fmt.Sprintf("%08b", v[i]))
	}
	return strings.Join(parts, "_")
}

func main() {
	buf := make([]byte, binary.MaxVarintLen64)
	for _, x := range []uint64{254, 255, 256, 257, 65534, 65535, 65536, 65537, 0x200000, 0x1fffff} {
		v := buf[:binary.PutUvarint(buf, x)]
		d, _ := binary.Uvarint(v)
		fmt.Printf("int: %7d bin: %26s vlq: %35s vlq->int: %7d\n", x, binString(x), vlqString(v), d)
	}
}
