// Rosetta Code: UTF-8 encode and decode - https://rosettacode.org/wiki/UTF-8_encode_and_decode
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

// Encode one code point as 1 to 4 UTF-8 bytes; returns the bytes and their count.
to_utf8 :: proc(cp: u32) -> (out: [4]u8, n: int) {
	switch {
	case cp < 0x80:
		out[0] = u8(cp)
		n = 1
	case cp < 0x800:
		out[0] = u8(0xC0 | (cp >> 6))
		out[1] = u8(0x80 | (cp & 0x3F))
		n = 2
	case cp < 0x10000:
		out[0] = u8(0xE0 | (cp >> 12))
		out[1] = u8(0x80 | ((cp >> 6) & 0x3F))
		out[2] = u8(0x80 | (cp & 0x3F))
		n = 3
	case:
		out[0] = u8(0xF0 | (cp >> 18))
		out[1] = u8(0x80 | ((cp >> 12) & 0x3F))
		out[2] = u8(0x80 | ((cp >> 6) & 0x3F))
		out[3] = u8(0x80 | (cp & 0x3F))
		n = 4
	}
	return
}

// Decode the UTF-8 bytes of one character back to its code point.
to_cp :: proc(b: [4]u8) -> u32 {
	b0 := u32(b[0])
	switch {
	case b0 < 0x80:
		return b0
	case b0 < 0xE0:
		return ((b0 & 0x1F) << 6) | (u32(b[1]) & 0x3F)
	case b0 < 0xF0:
		return ((b0 & 0x0F) << 12) | ((u32(b[1]) & 0x3F) << 6) | (u32(b[2]) & 0x3F)
	}
	return ((b0 & 0x07) << 18) | ((u32(b[1]) & 0x3F) << 12) | ((u32(b[2]) & 0x3F) << 6) | (u32(b[3]) & 0x3F)
}

// Odin's core library has no Unicode character names.
name_of :: proc(cp: u32) -> string {
	switch cp {
	case 0x0041:  return "LATIN CAPITAL LETTER A"
	case 0x00F6:  return "LATIN SMALL LETTER O WITH DIAERESIS"
	case 0x0416:  return "CYRILLIC CAPITAL LETTER ZHE"
	case 0x20AC:  return "EURO SIGN"
	case 0x1D11E: return "MUSICAL SYMBOL G CLEF"
	}
	return ""
}

main :: proc() {
	input := [?]u32{0x0041, 0x00F6, 0x0416, 0x20AC, 0x1D11E}
	fmt.println("Char  Name                                 Unicode  UTF-8         Decoded")
	for cp in input {
		bytes, n := to_utf8(cp)
		decoded := to_cp(bytes)
		again, an := to_utf8(decoded)

		hex: strings.Builder
		strings.builder_init(&hex)
		defer strings.builder_destroy(&hex)
		for i in 0 ..< n {
			if i > 0 { strings.write_byte(&hex, ' ') }
			fmt.sbprintf(&hex, "%02X", bytes[i])
		}

		first := cp <= 0xFFFF ? 4 : 5
		m := decoded <= 0xFFFF ? 12 : 11
		name := name_of(cp)
		fmt.printf("%s%*s  %-35s  U+%05X  %-*s  %s\n",
			string(bytes[:n]), first - 1, "", name, cp, m, strings.to_string(hex), string(again[:an]))
	}
}
