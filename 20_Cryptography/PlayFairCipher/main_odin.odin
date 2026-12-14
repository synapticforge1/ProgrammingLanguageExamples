// Rosetta Code: Playfair cipher - https://rosettacode.org/wiki/Playfair_cipher
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

Playfair_Option :: enum {
	No_Q,
	I_Equals_J,
}

Playfair :: struct {
	pfo:   Playfair_Option,
	table: [5][5]u8,
}

upper :: proc(c: u8) -> u8 {
	return c - 32 if c >= 'a' && c <= 'z' else c
}

playfair_init :: proc(p: ^Playfair, keyword: string, pfo: Playfair_Option) {
	p.pfo = pfo
	// Build table.
	used: [26]bool
	if pfo == .No_Q {
		used[16] = true // Q used
	} else {
		used[9] = true // J used
	}
	alphabet := "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
	n := 0 // cells filled
	// The keyword comes first, then the alphabet.
	for k := 0; n < 25; k += 1 {
		raw := keyword[k] if k < len(keyword) else alphabet[k - len(keyword)]
		c := upper(raw)
		if c < 'A' || c > 'Z' {
			continue
		}
		d := int(c - 'A')
		if !used[d] {
			p.table[n / 5][n % 5] = c
			used[d] = true
			n += 1
		}
	}
}

get_clean_text :: proc(p: ^Playfair, plain: string) -> string {
	clean: strings.Builder
	strings.builder_init(&clean)
	prev: u8 = 0
	for raw in transmute([]u8)plain {
		next := upper(raw)
		if next < 'A' || next > 'Z' || (next == 'Q' && p.pfo == .No_Q) {
			continue
		}
		if next == 'J' && p.pfo == .I_Equals_J {
			next = 'I'
		}
		if next == prev {
			strings.write_byte(&clean, 'X')
		}
		strings.write_byte(&clean, next)
		prev = next
	}
	l := strings.builder_len(clean)
	if l % 2 == 1 {
		// Dangling letter at end so add another letter to complete digram.
		if clean.buf[l - 1] != 'X' {
			strings.write_byte(&clean, 'X')
		} else {
			strings.write_byte(&clean, 'Z')
		}
	}
	return strings.to_string(clean)
}

find_char :: proc(p: ^Playfair, c: u8) -> (int, int) {
	for i in 0 ..< 5 {
		for j in 0 ..< 5 {
			if p.table[i][j] == c {
				return i, j
			}
		}
	}
	return -1, -1
}

encode :: proc(p: ^Playfair, plain: string) -> string {
	clean := get_clean_text(p, plain)
	cipher: strings.Builder
	strings.builder_init(&cipher)
	l := len(clean)
	for i := 0; i < l; i += 2 {
		row1, col1 := find_char(p, clean[i])
		row2, col2 := find_char(p, clean[i + 1])
		switch {
		case row1 == row2:
			strings.write_byte(&cipher, p.table[row1][(col1 + 1) % 5])
			strings.write_byte(&cipher, p.table[row2][(col2 + 1) % 5])
		case col1 == col2:
			strings.write_byte(&cipher, p.table[(row1 + 1) % 5][col1])
			strings.write_byte(&cipher, p.table[(row2 + 1) % 5][col2])
		case:
			strings.write_byte(&cipher, p.table[row1][col2])
			strings.write_byte(&cipher, p.table[row2][col1])
		}
		if i < l - 2 {
			strings.write_byte(&cipher, ' ')
		}
	}
	return strings.to_string(cipher)
}

decode :: proc(p: ^Playfair, cipher_text: string) -> string {
	decoded: strings.Builder
	strings.builder_init(&decoded)
	l := len(cipher_text)
	// cipher_text will include spaces so we need to skip them.
	for i := 0; i < l; i += 3 {
		row1, col1 := find_char(p, cipher_text[i])
		row2, col2 := find_char(p, cipher_text[i + 1])
		switch {
		case row1 == row2:
			strings.write_byte(&decoded, p.table[row1][(col1 + 4) % 5])
			strings.write_byte(&decoded, p.table[row2][(col2 + 4) % 5])
		case col1 == col2:
			strings.write_byte(&decoded, p.table[(row1 + 4) % 5][col1])
			strings.write_byte(&decoded, p.table[(row2 + 4) % 5][col2])
		case:
			strings.write_byte(&decoded, p.table[row1][col2])
			strings.write_byte(&decoded, p.table[row2][col1])
		}
		if i < l - 3 {
			strings.write_byte(&decoded, ' ')
		}
	}
	return strings.to_string(decoded)
}

print_table :: proc(p: ^Playfair) {
	fmt.println("The table to be used is :\n")
	for i in 0 ..< 5 {
		for j in 0 ..< 5 {
			if j > 0 {
				fmt.print(" ")
			}
			fmt.printf("%c", p.table[i][j])
		}
		fmt.println()
	}
}

main :: proc() {
	// Fixed input (the task's example); J = I.
	pf: Playfair
	playfair_init(&pf, "Playfair example", .I_Equals_J)
	print_table(&pf)
	encoded := encode(&pf, "Hide the gold in...the TREESTUMP!!!")
	fmt.printf("\nEncoded text is : %s\n", encoded)
	fmt.printf("Decoded text is : %s\n", decode(&pf, encoded))
}
