// Rosetta Code: LZW compression - https://rosettacode.org/wiki/LZW_compression
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

// A one-byte string.
one :: proc(b: u8) -> string {
	buf := []u8{b}
	return strings.clone_from_bytes(buf)
}

// Compress a string to a list of output symbols.
compress :: proc(uncompressed: string) -> [dynamic]int {
	// Build the dictionary.
	dict_size := 256
	dictionary := make(map[string]int)
	for i in 0 ..< 256 {
		dictionary[one(u8(i))] = i
	}

	result: [dynamic]int
	w := ""
	for i in 0 ..< len(uncompressed) {
		c := one(uncompressed[i])
		wc := strings.concatenate({w, c})
		if _, ok := dictionary[wc]; ok {
			w = wc
		} else {
			append(&result, dictionary[w])
			// Add wc to the dictionary.
			dictionary[wc] = dict_size
			dict_size += 1
			w = c
		}
	}

	if len(w) > 0 {
		// Output the code for w.
		append(&result, dictionary[w])
	}
	return result
}

// Decompress a list of output symbols to a string.
decompress :: proc(compressed: []int) -> (string, bool) {
	// Build the dictionary.
	dictionary: [dynamic]string
	for i in 0 ..< 256 {
		append(&dictionary, one(u8(i)))
	}

	w := dictionary[compressed[0]]
	result := strings.builder_make()
	strings.write_string(&result, w)
	for k in compressed[1:] {
		entry: string
		if k < len(dictionary) {
			entry = dictionary[k]
		} else if k == len(dictionary) {
			entry = strings.concatenate({w, w[:1]})
		} else {
			return "", false
		}
		strings.write_string(&result, entry)

		// Add w+entry[0] to the dictionary.
		append(&dictionary, strings.concatenate({w, entry[:1]}))
		w = entry
	}
	return strings.to_string(result), true
}

main :: proc() {
	compressed := compress("TOBEORNOTTOBEORTOBEORNOT")
	fmt.print("[")
	for code, i in compressed {
		if i > 0 {
			fmt.print(", ")
		}
		fmt.print(code)
	}
	fmt.println("]")
	decompressed, ok := decompress(compressed[:])
	if !ok {
		fmt.println("Bad compressed symbol")
		return
	}
	fmt.println(decompressed)
}
