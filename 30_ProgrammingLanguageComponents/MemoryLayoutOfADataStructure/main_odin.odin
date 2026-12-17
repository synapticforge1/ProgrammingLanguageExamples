// Rosetta Code: Memory layout of a data structure - https://rosettacode.org/wiki/Memory_layout_of_a_data_structure
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

// A bit_field has exact bit positions: the first field is the lowest bit.
Rs232P9 :: bit_field u16 {
	cd:  bool | 1,
	rd:  bool | 1,
	td:  bool | 1,
	dtr: bool | 1,
	sg:  bool | 1,
	dsr: bool | 1,
	rts: bool | 1,
	cts: bool | 1,
	ri:  bool | 1,
	_:   u16  | 7,
}

bit :: proc(b: bool) -> int {
	return b ? 1 : 0
}

main :: proc() {
	p := Rs232P9{cd = true, td = true, ri = true}
	word := transmute(u16)p
	fmt.println("RS-232 9-pin plug as an Odin bit_field over u16")
	fmt.printfln("size: %d bytes", size_of(Rs232P9))
	fmt.printfln("word: 0x%04x", word)
	fmt.printfln("CD=%d RD=%d TD=%d DTR=%d SG=%d DSR=%d RTS=%d CTS=%d RI=%d",
		bit(p.cd), bit(p.rd), bit(p.td), bit(p.dtr), bit(p.sg), bit(p.dsr), bit(p.rts), bit(p.cts), bit(p.ri))
}
