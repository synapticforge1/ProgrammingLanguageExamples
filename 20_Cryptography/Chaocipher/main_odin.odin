// Rosetta Code: Chaocipher - https://rosettacode.org/wiki/Chaocipher
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

L_ALPHABET := "HXUCZVAMDSLKPEFJRIGTWOBNYQ"
R_ALPHABET := "PTLNBQDEOYSFAVZKGJRIHWXUMC"

index_of :: proc(a: ^[26]u8, c: u8) -> int {
	for i in 0 ..< 26 {
		if a[i] == c {
			return i
		}
	}
	return -1
}

// encrypt true: look up in the right wheel, read the left; false is the reverse.
chao :: proc(text: string, out: []u8, encrypt: bool, show: bool) {
	left, right, temp: [26]u8
	for i in 0 ..< 26 {
		left[i] = L_ALPHABET[i]
		right[i] = R_ALPHABET[i]
	}
	if show {
		fmt.println("======================================================")
		fmt.println("          left:                     right: ")
		fmt.println("======================================================")
		fmt.printf("%s %s\n\n", string(left[:]), string(right[:]))
	}
	for i in 0 ..< len(text) {
		index: int
		if encrypt {
			index = index_of(&right, text[i])
			out[i] = left[index]
		} else {
			index = index_of(&left, text[i])
			out[i] = right[index]
		}

		// permute left
		for j in index ..< 26 {temp[j - index] = left[j]}
		for j in 0 ..< index {temp[26 - index + j] = left[j]}
		store := temp[1]
		for j in 2 ..< 14 {temp[j - 1] = temp[j]}
		temp[13] = store
		left = temp

		// permute right
		for j in index ..< 26 {temp[j - index] = right[j]}
		for j in 0 ..< index {temp[26 - index + j] = right[j]}
		store = temp[0]
		for j in 1 ..< 26 {temp[j - 1] = temp[j]}
		temp[25] = store
		store = temp[2]
		for j in 3 ..< 14 {temp[j - 1] = temp[j]}
		temp[13] = store
		right = temp

		if show {
			fmt.printf("%s %s\n", string(left[:]), string(right[:]))
		}
	}
}

main :: proc() {
	plain := "WELLDONEISBETTERTHANWELLSAID"
	cipher: [28]u8
	plain2: [28]u8
	scratch: [28]u8
	fmt.printf("L: %s\n", L_ALPHABET)
	fmt.printf("R: %s\n", R_ALPHABET)
	fmt.printf("I: %s\n", plain)
	chao(plain, cipher[:], true, false)
	fmt.printf("O: %s\n\n", string(cipher[:]))
	chao(plain, scratch[:], true, true)
	chao(string(cipher[:]), plain2[:], false, false)
	fmt.printf("\nD: %s\n", string(plain2[:]))
}
