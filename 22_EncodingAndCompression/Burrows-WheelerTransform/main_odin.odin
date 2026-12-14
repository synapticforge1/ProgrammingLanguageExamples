// Rosetta Code: Burrows–Wheeler transform - https://rosettacode.org/wiki/Burrows%E2%80%93Wheeler_transform
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:slice"
import "core:strings"

STX :: "\x02"
ETX :: "\x03"

bwt :: proc(s: string) -> (string, bool) {
	if strings.contains(s, STX) || strings.contains(s, ETX) {
		return "", false
	}
	ss := strings.concatenate({STX, s, ETX})
	le := len(ss)
	table := make([]string, le)
	for i in 0 ..< le {
		table[i] = strings.concatenate({ss[i:], ss[:i]})
	}
	slice.sort_by(table, proc(a, b: string) -> bool {return a < b})
	last := make([]u8, le)
	for i in 0 ..< le {
		last[i] = table[i][le - 1]
	}
	return string(last), true
}

ibwt :: proc(r: string) -> string {
	le := len(r)
	table := make([]string, le)
	for _ in 0 ..< le {
		for i in 0 ..< le {
			table[i] = strings.concatenate({r[i:i + 1], table[i]})
		}
		slice.sort_by(table, proc(a, b: string) -> bool {return a < b})
	}
	for row in table {
		if strings.has_suffix(row, ETX) {
			return row[1:le - 1]
		}
	}
	return ""
}

make_printable :: proc(s: string) -> string {
	t, _ := strings.replace_all(s, STX, "^")
	u, _ := strings.replace_all(t, ETX, "|")
	return u
}

main :: proc() {
	tests := [?]string{
		"banana",
		"appellee",
		"dogwood",
		"TO BE OR NOT TO BE OR WANT TO BE OR NOT?",
		"SIX.MIXED.PIXIES.SIFT.SIXTY.PIXIE.DUST.BOXES",
		"\x02ABC\x03",
	}
	for test in tests {
		fmt.println(make_printable(test))
		fmt.print(" --> ")
		t, ok := bwt(test)
		if !ok {
			fmt.println("String can't contain STX or ETX")
			continue
		}
		fmt.println(make_printable(t))
		r := ibwt(t)
		fmt.println(" -->", r)
		fmt.println()
	}
}
