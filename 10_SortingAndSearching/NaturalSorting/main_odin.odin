// Rosetta Code: Natural sorting - https://rosettacode.org/wiki/Natural_sorting
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

// which pre-transform (features 6-9) a list uses before the natural-sort preprocessing
Pre :: enum { None, Title, Accents, Ligatures, Replacements }

Test :: struct {
	list: []string,
	pre:  Pre,
	disp: bool,
}

ACCENTS_TBL := []string{
	"À", "A", "Á", "A", "Â", "A", "Ã", "A", "Ä", "A", "Å", "A", "Ç", "C",
	"È", "E", "É", "E", "Ê", "E", "Ë", "E", "Ì", "I", "Í", "I", "Î", "I", "Ï", "I",
	"Ñ", "N", "Ò", "O", "Ó", "O", "Ô", "O", "Õ", "O", "Ö", "O", "Ø", "O",
	"Ù", "U", "Ú", "U", "Û", "U", "Ü", "U", "Ý", "Y", "Ÿ", "Y",
	"à", "a", "á", "a", "â", "a", "ã", "a", "ä", "a", "å", "a", "ç", "c",
	"è", "e", "é", "e", "ê", "e", "ë", "e", "ì", "i", "í", "i", "î", "i", "ï", "i",
	"ñ", "n", "ò", "o", "ó", "o", "ô", "o", "õ", "o", "ö", "o", "ø", "o",
	"ù", "u", "ú", "u", "û", "u", "ü", "u", "ý", "y", "ÿ", "y",
}
LIGATURES_TBL := []string{"Æ", "AE", "Ĳ", "IJ", "Œ", "OE", "æ", "ae", "ĳ", "ij", "œ", "oe"}
REPLACEMENTS_TBL := []string{"ß", "ss", "ſ", "s", "ʒ", "s"}
DISPLAY_TBL := []string{"\t", "\\t", "\n", "\\n", "\v", "\\u000b", "\f", "\\u000c", "\r", "\\r"}

// replace every occurrence of pairs[2k] by pairs[2k+1]
replace_all :: proc(s: string, pairs: []string) -> string {
	r := s
	for k := 0; k < len(pairs); k += 2 {
		r, _ = strings.replace_all(r, pairs[k], pairs[k + 1], context.temp_allocator)
	}
	return r
}

// features 6-9 (not in the RC Go code)
title :: proc(s: string) -> string {
	for p in ([]string{"the ", "an ", "a "}) {
		if len(s) >= len(p) && strings.equal_fold(s[:len(p)], p) {
			return s[len(p):]
		}
	}
	return s
}

is_space :: proc(c: u8) -> bool { return c == ' ' || (c >= 9 && c <= 13) }
is_digit :: proc(c: u8) -> bool { return c >= '0' && c <= '9' }

// RC preprocessing: collapse whitespace runs to one space, trim, lower-case
normalize :: proc(s: string) -> string {
	b := strings.builder_make(context.temp_allocator)
	gap := false
	for i in 0 ..< len(s) {
		c := s[i]
		if is_space(c) {
			gap = true
			continue
		}
		if gap && strings.builder_len(b) > 0 {
			strings.write_byte(&b, ' ')
		}
		gap = false
		strings.write_byte(&b, c + 32 if c >= 'A' && c <= 'Z' else c)
	}
	return strings.to_string(b)
}

key_of :: proc(str: string, pre: Pre) -> string {
	s := str
	switch pre {
	case .None:
	case .Title:        s = title(s)
	case .Accents:      s = replace_all(s, ACCENTS_TBL)
	case .Ligatures:    s = replace_all(s, LIGATURES_TBL)
	case .Replacements: s = replace_all(s, REPLACEMENTS_TBL)
	}
	return normalize(s)
}

// end of the digit run (or non-digit run) that starts at i
run_end :: proc(s: string, start: int) -> int {
	i := start
	d := is_digit(s[i])
	for i < len(s) && is_digit(s[i]) == d {
		i += 1
	}
	return i
}

// rule 2 of "numeric sub-fields" from the talk page: compare the strings token by token;
// a number is less than a string, numbers compare by value, strings by code point
natural_cmp :: proc(a, b: string) -> int {
	i, j := 0, 0
	for i < len(a) && j < len(b) {
		ie := run_end(a, i)
		je := run_end(b, j)
		da := is_digit(a[i])
		db := is_digit(b[j])
		c: int
		if da && db {
			na := a[i:ie]
			nb := b[j:je]
			for len(na) > 0 && na[0] == '0' { na = na[1:] }
			for len(nb) > 0 && nb[0] == '0' { nb = nb[1:] }
			if len(na) != len(nb) {
				c = -1 if len(na) < len(nb) else 1
			} else {
				c = strings.compare(na, nb)
			}
		} else if da {
			c = -1
		} else if db {
			c = 1
		} else {
			c = strings.compare(a[i:ie], b[j:je])
		}
		if c != 0 { return c }
		i = ie
		j = je
	}
	if i < len(a) { return 1 }
	if j < len(b) { return -1 }
	return 0
}

main :: proc() {
	tests := []Test{
		{{"ignore leading spaces: 2-2", " ignore leading spaces: 2-1",
		  "  ignore leading spaces: 2+0", "   ignore leading spaces: 2+1"}, .None, false},
		{{"ignore m.a.s spaces: 2-2", "ignore m.a.s  spaces: 2-1",
		  "ignore m.a.s   spaces: 2+0", "ignore m.a.s    spaces: 2+1"}, .None, false},
		{{"Equiv. spaces: 3-3", "Equiv.\rspaces: 3-2", "Equiv.\fspaces: 3-1",
		  "Equiv.\vspaces: 3+0", "Equiv.\nspaces: 3+1", "Equiv.\tspaces: 3+2"}, .None, true},
		{{"cASE INDEPENENT: 3-2", "caSE INDEPENENT: 3-1",
		  "casE INDEPENENT: 3+0", "case INDEPENENT: 3+1"}, .None, false},
		{{"foo100bar99baz0.txt", "foo100bar10baz0.txt",
		  "foo1000bar99baz10.txt", "foo1000bar99baz9.txt"}, .None, false},
		{{"The Wind in the Willows", "The 40th step more",
		  "The 39 steps", "Wanda"}, .Title, false},
		{{"Equiv. ý accents: 2-2", "Equiv. Ý accents: 2-1",
		  "Equiv. y accents: 2+0", "Equiv. Y accents: 2+1"}, .Accents, false},
		{{"Ĳ ligatured ij", "no ligature"}, .Ligatures, false},
		{{"Start with an ʒ: 2-2", "Start with an ſ: 2-1",
		  "Start with an ß: 2+0", "Start with an s: 2+1"}, .Replacements, false},
	}

	fmt.println("The 9 string lists, sorted 'naturally':\n")
	for test, t in tests {
		if t > 0 { fmt.println() }
		n := len(test.list)
		items: [6]string
		keys: [6]string
		for s, i in test.list {
			items[i] = s
			keys[i] = key_of(s, test.pre)
		}
		// insertion sort on the keys (stable)
		for i in 1 ..< n {
			k := keys[i]
			it := items[i]
			j := i
			for j > 0 && natural_cmp(keys[j - 1], k) > 0 {
				keys[j] = keys[j - 1]
				items[j] = items[j - 1]
				j -= 1
			}
			keys[j] = k
			items[j] = it
		}
		for i in 0 ..< n {
			shown := replace_all(items[i], DISPLAY_TBL) if test.disp else items[i]
			fmt.printf("'%s'\n", shown)
		}
	}
}
