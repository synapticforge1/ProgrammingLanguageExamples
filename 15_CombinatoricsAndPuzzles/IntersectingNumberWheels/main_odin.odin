// Rosetta Code: Intersecting number wheels - https://rosettacode.org/wiki/Intersecting_number_wheels
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

Wheel :: struct {
	seq: string,
	pos: int,
}

cycle :: proc(w: ^Wheel) -> u8 {
	c := w.seq[w.pos]
	w.pos = (w.pos + 1) % len(w.seq)
	return c
}

// Turns the wheel named k and follows any wheel names until a digit comes up.
print_one :: proc(k: u8, m: ^map[u8]Wheel) {
	w, ok := &m[k]
	if !ok {
		fmt.printfln("Missing the wheel for: %c", k)
		return
	}
	c := cycle(w)
	if c >= '0' && c <= '9' {
		fmt.printf(" %c", c)
	} else {
		print_one(c, m)
	}
}

exec :: proc(start: u8, m: ^map[u8]Wheel, text: string) {
	fmt.printfln("Intersecting Number Wheel group:\n  %s\n  Generates:", text)
	fmt.print("   ")
	for _ in 0 ..< 20 {
		print_one(start, m)
	}
	fmt.println(" ...\n")
}

main :: proc() {
	{
		m := make(map[u8]Wheel)
		defer delete(m)
		m['A'] = Wheel{"123", 0}
		exec('A', &m, "A: 1 2 3")
	}
	{
		m := make(map[u8]Wheel)
		defer delete(m)
		m['A'] = Wheel{"1B2", 0}
		m['B'] = Wheel{"34", 0}
		exec('A', &m, "A: 1 B 2; B: 3 4")
	}
	{
		m := make(map[u8]Wheel)
		defer delete(m)
		m['A'] = Wheel{"1DD", 0}
		m['D'] = Wheel{"678", 0}
		exec('A', &m, "A: 1 D D; D: 6 7 8")
	}
	{
		m := make(map[u8]Wheel)
		defer delete(m)
		m['A'] = Wheel{"1BC", 0}
		m['B'] = Wheel{"34", 0}
		m['C'] = Wheel{"5B", 0}
		exec('A', &m, "A: 1 B C; B: 3 4; C: 5 B")
	}
}
