// Rosetta Code: Base64 encode data - https://rosettacode.org/wiki/Base64_encode_data
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"

ALPHA := "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

main :: proc() {
	data, err := os.read_entire_file_from_path("rsc/favicon.ico", context.allocator)
	if err != nil {
		fmt.eprintln("cannot read rsc/favicon.ico")
		return
	}
	out := make([dynamic]u8)
	for i := 0; i < len(data); i += 3 {
		n := min(3, len(data) - i)
		u: u32 = u32(data[i]) << 16
		if n > 1 { u |= u32(data[i + 1]) << 8 }
		if n > 2 { u |= u32(data[i + 2]) }
		append(&out, ALPHA[u >> 18])
		append(&out, ALPHA[(u >> 12) & 63])
		append(&out, n < 2 ? '=' : ALPHA[(u >> 6) & 63])
		append(&out, n < 3 ? '=' : ALPHA[u & 63])
	}
	fmt.println(string(out[:]))
}
