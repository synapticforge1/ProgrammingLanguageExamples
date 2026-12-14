// Rosetta Code: Bifid cipher - https://rosettacode.org/wiki/Bifid_cipher
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

// Index of ch in the square (J shares the cell of I in a 5 x 5 square), or -1 when it is not there.
find :: proc(ch: u8, alphabet: string, n: int) -> int {
	c := ch
	if n == 5 && c == 'J' {
		c = 'I'
	}
	for j in 0 ..< n * n {
		if c == alphabet[j] {
			return j
		}
	}
	return -1
}

// Letters that are not in the square (spaces) are ignored.
encrypt :: proc(msg: string, alphabet: string, n: int) -> string {
	rows := make([dynamic]int)
	cols := make([dynamic]int)
	defer delete(rows)
	defer delete(cols)
	for i in 0 ..< len(msg) {
		index := find(msg[i], alphabet, n)
		if index >= 0 {
			append(&rows, index / n)
			append(&cols, index % n)
		}
	}
	append(&rows, ..cols[:])
	result := strings.builder_make()
	for i := 0; i + 1 < len(rows); i += 2 {
		strings.write_byte(&result, alphabet[rows[i] * n + rows[i + 1]])
	}
	return strings.to_string(result)
}

decrypt :: proc(msg: string, alphabet: string, n: int) -> string {
	numbers := make([dynamic]int)
	defer delete(numbers)
	for i in 0 ..< len(msg) {
		index := find(msg[i], alphabet, n)
		if index >= 0 {
			append(&numbers, index / n)
			append(&numbers, index % n)
		}
	}
	middle := len(numbers) / 2
	result := strings.builder_make()
	for i in 0 ..< middle {
		strings.write_byte(&result, alphabet[numbers[i] * n + numbers[middle + i]])
	}
	return strings.to_string(result)
}

// Prints the square the way Python's pprint prints a tuple of tuples.
display :: proc(alphabet: string, n: int) {
	for r in 0 ..< n {
		fmt.print(r == 0 ? "((" : " (")
		for c in 0 ..< n {
			if c > 0 {
				fmt.print(", ")
			}
			fmt.printf("'%c'", alphabet[r * n + c])
		}
		fmt.println(r == n - 1 ? "))" : "),")
	}
}

run_test :: proc(msg: string, alphabet: string, n: int) {
	display(alphabet, n)
	fmt.printfln("Message  : %s", msg)
	cipher := encrypt(msg, alphabet, n)
	fmt.printfln("Encrypted: %s", cipher)
	decrypted := decrypt(cipher, alphabet, n)
	fmt.printfln("Decrypted: %s", decrypted)
	fmt.println()
	delete(cipher)
	delete(decrypted)
}

main :: proc() {
	upper :: "THE INVASION WILL START ON THE FIRST OF JANUARY"
	no_j :: "THE INVASION WILL START ON THE FIRST OF IANUARY"
	run_test("ATTACKATDAWN", "ABCDEFGHIKLMNOPQRSTUVWXYZ", 5)
	run_test("FLEEATONCE", "BGWKZQPNDSIOAXEFCLUMTHYVR", 5)
	run_test("FLEEATONCE", "ABCDEFGHIKLMNOPQRSTUVWXYZ", 5)
	run_test(no_j, "PLAYFIREXMBCDGHKNOQSTUVWZ", 5)
	run_test(upper, "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789", 6)
}
