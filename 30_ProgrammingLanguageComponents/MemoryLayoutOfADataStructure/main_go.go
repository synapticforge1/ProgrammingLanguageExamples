// Rosetta Code: Memory layout of a data structure - https://rosettacode.org/wiki/Memory_layout_of_a_data_structure
// Based on the Rosetta Code Go solution (GFDL 1.3), with the size and the pins added. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"unsafe"
)

type rs232p9 uint16

const (
	CD9  rs232p9 = 1 << iota // Carrier detect
	RD9                      // Received data
	TD9                      // Transmitted data
	DTR9                     // Data terminal ready
	SG9                      // signal ground
	DSR9                     // Data set ready
	RTS9                     // Request to send
	CTS9                     // Clear to send
	RI9                      // Ring indicator
)

func main() {
	// set some nonsense bits just for example
	p := RI9 | TD9 | CD9
	fmt.Printf("Type=%T value=%#04x\n", p, p)
	fmt.Printf("size: %d bytes (unsafe.Sizeof)\n", unsafe.Sizeof(p))
	names := []string{"CD", "RD", "TD", "DTR", "SG", "DSR", "RTS", "CTS", "RI"}
	line := ""
	for i, n := range names {
		if i > 0 {
			line += " "
		}
		bit := 0
		if p&(1<<uint(i)) != 0 {
			bit = 1
		}
		line += fmt.Sprintf("%s=%d", n, bit)
	}
	fmt.Println(line)
}
