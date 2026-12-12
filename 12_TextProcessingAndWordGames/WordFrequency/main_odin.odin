// Rosetta Code: Word frequency - https://rosettacode.org/wiki/Word_frequency
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"
import "core:slice"
import "core:strings"

Word_Count :: struct {
	word:  string,
	count: int,
	first: int, // index of first occurrence: breaks ties, like Python's Counter
}

// Decode one UTF-8 code point at t[i^], advancing i^.
next_cp :: proc(t: []byte, i: ^int) -> u32 {
	c := u32(t[i^])
	i^ += 1
	extra := 0
	if c >= 0xF0 {
		extra = 3
	} else if c >= 0xE0 {
		extra = 2
	} else if c >= 0xC0 {
		extra = 1
	}
	if extra > 0 {
		c &= 0x3F >> uint(extra)
		for extra > 0 && i^ < len(t) {
			c = (c << 6) | u32(t[i^] & 0x3F)
			i^ += 1
			extra -= 1
		}
	}
	return c
}

// Like Python's \w for this text: letters, digits and '_' (Latin-1 and Latin Extended-A letters, vulgar fractions).
is_word :: proc(c: u32) -> bool {
	if c < 0x80 {
		return (c >= '0' && c <= '9') || (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_'
	}
	if c == 0xAA || c == 0xB5 || c == 0xBA || c == 0xB2 || c == 0xB3 || c == 0xB9 || (c >= 0xBC && c <= 0xBE) {
		return true
	}
	return (c >= 0xC0 && c <= 0xFF && c != 0xD7 && c != 0xF7) || (c >= 0x100 && c <= 0x17F)
}

to_lower :: proc(c: u32) -> u32 {
	if c >= 'A' && c <= 'Z' {
		return c + 32
	}
	if (c >= 0xC0 && c <= 0xDE && c != 0xD7) || c == 0x152 {
		return c == 0x152 ? 0x153 : c + 32
	}
	return c
}

put_utf8 :: proc(out: ^[dynamic]byte, c: u32) {
	if c < 0x80 {
		append(out, byte(c))
	} else if c < 0x800 {
		append(out, byte(0xC0 | (c >> 6)))
		append(out, byte(0x80 | (c & 0x3F)))
	} else {
		append(out, byte(0xE0 | (c >> 12)))
		append(out, byte(0x80 | ((c >> 6) & 0x3F)))
		append(out, byte(0x80 | (c & 0x3F)))
	}
}

words: [dynamic]Word_Count
index: map[string]int

add_word :: proc(w: []byte) {
	key := string(w)
	if i, ok := index[key]; ok {
		words[i].count += 1
		return
	}
	copy := strings.clone(key)
	index[copy] = len(words)
	append(&words, Word_Count{copy, 1, len(words)})
}

get_top_words :: proc(filename: string, count: int) -> bool {
	text, err := os.read_entire_file(filename, context.allocator)
	if err != nil {
		fmt.eprintfln("cannot open %s", filename)
		return false
	}

	word: [dynamic]byte
	i := 0
	for i < len(text) {
		c := next_cp(text, &i)
		if is_word(c) {
			put_utf8(&word, to_lower(c))
		} else if len(word) > 0 {
			add_word(word[:])
			clear(&word)
		}
	}
	if len(word) > 0 {
		add_word(word[:])
	}

	// Sort words in decreasing order of frequency
	slice.sort_by(words[:], proc(a, b: Word_Count) -> bool {
		if a.count != b.count {
			return a.count > b.count
		}
		return a.first < b.first
	})

	// Print the most common words
	n := min(count, len(words))
	fmt.printfln("%10s %6s", "WORD", "COUNT")
	for k in 0 ..< n {
		fmt.printfln("%10s %6d", words[k].word, words[k].count)
	}
	return true
}

main :: proc() {
	if !get_top_words("rsc/les_mis_135-0.txt", 10) {
		os.exit(1)
	}
}
