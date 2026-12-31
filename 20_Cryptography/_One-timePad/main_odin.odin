// Rosetta Code: One-time pad - https://rosettacode.org/wiki/One-time_pad
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"
import "core:strings"

PAD :: "rsc/pad.1tp" // the task's Wikipedia example pad (never changed)
COPY :: "otp_demo.1tp" // temporary working copy, deleted at the end
MESSAGE :: "SEND MORE MONEY TO THE OLD MILL AT NOON"

// Keep only the letters A-Z (whitespace and the '-' used mark are ignored).
letters :: proc(s: string) -> string {
	sb: strings.Builder
	for c in transmute([]u8)s {
		u := c
		if u >= 'a' && u <= 'z' {
			u -= 32
		}
		if u >= 'A' && u <= 'Z' {
			strings.write_byte(&sb, u)
		}
	}
	return strings.to_string(sb)
}

// Vigenere-style letter addition: sign +1 encrypts, -1 decrypts.
shift :: proc(text, key: string, sign: int) -> string {
	out := make([]u8, len(text))
	for i in 0 ..< len(text) {
		v := ((int(text[i]) - 65 + sign * (int(key[i]) - 65)) % 26 + 26) % 26
		out[i] = u8(v + 65)
	}
	return string(out)
}

read_lines :: proc(name: string) -> []string {
	data, err := os.read_entire_file_from_path(name, context.allocator)
	if err != nil {
		fmt.eprintln("cannot read", name)
		os.exit(1)
	}
	text := strings.trim_right(string(data), "\n")
	return strings.split(text, "\n")
}

write_lines :: proc(name: string, lines: []string) {
	joined := strings.concatenate({strings.join(lines, "\n"), "\n"})
	if os.write_entire_file(name, transmute([]u8)joined) != nil {
		fmt.eprintln("cannot write", name)
		os.exit(1)
	}
}

main :: proc() {
	pad_data, perr := os.read_entire_file_from_path(PAD, context.allocator)
	if perr != nil {
		fmt.eprintln("cannot read", PAD)
		os.exit(1)
	}
	if os.write_entire_file(COPY, pad_data) != nil {
		fmt.eprintln("cannot write", COPY)
		os.exit(1)
	}
	lines := read_lines(COPY)
	used := 0
	for l in lines {
		if strings.has_prefix(l, "-") {
			used += 1
		}
	}
	fmt.printfln("Pad copy %s: %d lines, %d used", COPY, len(lines), used)

	plain := letters(MESSAGE)
	fmt.printfln("Message    : %s", MESSAGE)
	fmt.printfln("Plaintext  : %s", plain)

	// Use the next unused pad line: find its index and mark it used with '-'.
	idx := 0
	for l, i in lines {
		if strings.has_prefix(l, " ") {
			idx = i
			break
		}
	}
	key := letters(lines[idx])[:len(plain)]
	lines[idx] = strings.concatenate({"-", lines[idx][1:]})
	fmt.printfln("Pad line   : %d", idx + 1)
	fmt.printfln("Key letters: %s", key)
	cipher := shift(plain, key, 1)
	fmt.printfln("Ciphertext : %s", cipher)
	write_lines(COPY, lines)

	fmt.println("Pad copy after encryption:")
	for l in read_lines(COPY) {
		fmt.println(strings.trim_right(l, " "))
	}

	// The receiver's side: the same pad line, now marked used, decrypts the message.
	again := read_lines(COPY)
	key = letters(again[idx])[:len(cipher)]
	fmt.printfln("Decrypted  : %s", shift(cipher, key, -1))

	if os.remove(COPY) != nil {
		fmt.eprintln("cannot delete", COPY)
		os.exit(1)
	}
	fmt.println("Pad copy deleted.")
}
