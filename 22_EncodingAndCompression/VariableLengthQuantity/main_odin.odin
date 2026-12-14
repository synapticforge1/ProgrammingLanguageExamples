// Rosetta Code: Variable-length quantity - https://rosettacode.org/wiki/Variable-length_quantity
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

to_seq :: proc(x: u64, out: ^[10]u8) -> int {
	i := 9
	for ; i > 0; i -= 1 {
		if x & (u64(127) << uint(i * 7)) != 0 {
			break
		}
	}
	for j := 0; j <= i; j += 1 {
		out[j] = u8((x >> uint((i - j) * 7)) & 127) | 128
	}
	out[i] ~= 128
	return i + 1
}

from_seq :: proc(seq: []u8) -> u64 {
	r: u64 = 0
	for b in seq {
		r = (r << 7) | u64(b & 127)
		if b & 128 == 0 {
			break
		}
	}
	return r
}

// Printing for the shared output: octets as groups of eight bits joined by '_'.
put_octet :: proc(sb: ^strings.Builder, b: u8, first: bool) {
	if !first {
		strings.write_byte(sb, '_')
	}
	for k := 7; k >= 0; k -= 1 {
		strings.write_byte(sb, ((b >> uint(k)) & 1) == 1 ? '1' : '0')
	}
}

main :: proc() {
	xs := [?]u64{254, 255, 256, 257, 65534, 65535, 65536, 65537, 0x200000, 0x1fffff}
	for x in xs {
		s: [10]u8
		n := to_seq(x, &s)

		b := strings.builder_make()
		defer strings.builder_destroy(&b)
		bn := 1
		for bn < 8 && (x >> uint(8 * bn)) != 0 {
			bn += 1
		}
		for i := bn - 1; i >= 0; i -= 1 {
			put_octet(&b, u8((x >> uint(8 * i)) & 255), i == bn - 1)
		}

		// Most significant group first, continuation flag set on all but the first octet.
		v := strings.builder_make()
		defer strings.builder_destroy(&v)
		for i := 0; i < n; i += 1 {
			put_octet(&v, (s[i] & 127) | (i > 0 ? 128 : 0), i == 0)
		}

		fmt.printfln("int: %7d bin: %26s vlq: %35s vlq->int: %7d", x, strings.to_string(b), strings.to_string(v), from_seq(s[:n]))
	}
}
