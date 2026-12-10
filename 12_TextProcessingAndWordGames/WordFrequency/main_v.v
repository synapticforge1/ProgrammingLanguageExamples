// Rosetta Code: Word frequency - https://rosettacode.org/wiki/Word_frequency
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data (UTF-8 words by hand, ties in first-seen order). See ATTRIBUTION.md.
import os

struct Entry {
	word  string
	first int
mut:
	count int
}

// Like Python's \w for this text: letters, digits and '_' (Latin-1 and Latin Extended-A letters, vulgar fractions).
fn is_word(c u32) bool {
	if c < 0x80 {
		return (c >= `0` && c <= `9`) || (c >= `a` && c <= `z`) || (c >= `A` && c <= `Z`) || c == `_`
	}
	if c == 0xAA || c == 0xB5 || c == 0xBA || c == 0xB2 || c == 0xB3 || c == 0xB9 || (c >= 0xBC && c <= 0xBE) {
		return true
	}
	return (c >= 0xC0 && c <= 0xFF && c != 0xD7 && c != 0xF7) || (c >= 0x100 && c <= 0x17F)
}

fn lower(c u32) u32 {
	if c >= `A` && c <= `Z` {
		return c + 32
	}
	if c == 0x152 {
		return 0x153
	}
	if c >= 0xC0 && c <= 0xDE && c != 0xD7 {
		return c + 32
	}
	return c
}

fn put_utf8(mut b []u8, c u32) {
	if c < 0x80 {
		b << u8(c)
	} else if c < 0x800 {
		b << u8(0xC0 | (c >> 6))
		b << u8(0x80 | (c & 0x3F))
	} else {
		b << u8(0xE0 | (c >> 12))
		b << u8(0x80 | ((c >> 6) & 0x3F))
		b << u8(0x80 | (c & 0x3F))
	}
}

fn main() {
	text := os.read_bytes('rsc/les_mis_135-0.txt') or { panic('Error reading file') }
	mut index := map[string]int{}
	mut entries := []Entry{}
	mut word := []u8{}
	n := text.len
	mut i := 0
	for i <= n {
		mut is_w := false
		mut cp := u32(0)
		if i < n {
			lead := text[i]
			i++
			cp = u32(lead)
			mut extra := 0
			if lead >= 0xF0 {
				extra = 3
			} else if lead >= 0xE0 {
				extra = 2
			} else if lead >= 0xC0 {
				extra = 1
			}
			if extra > 0 {
				cp &= u32(0x3F) >> u32(extra)
				for extra > 0 && i < n {
					cp = (cp << 6) | (u32(text[i]) & 0x3F)
					i++
					extra--
				}
			}
			is_w = is_word(cp)
		} else {
			i++ // end of text flushes the last word
		}
		if is_w {
			put_utf8(mut word, lower(cp))
		} else if word.len > 0 {
			w := word.bytestr()
			if w in index {
				entries[index[w]].count++
			} else {
				index[w] = entries.len
				entries << Entry{
					word: w
					first: entries.len
					count: 1
				}
			}
			word.clear()
		}
	}
	entries.sort_with_compare(fn (a &Entry, b &Entry) int {
		if a.count != b.count {
			return if a.count > b.count { -1 } else { 1 }
		}
		return if a.first < b.first { -1 } else { 1 } // ties keep first-seen order
	})
	println('${'WORD':10} ${'COUNT':6}')
	for e in entries[..10] {
		println('${e.word:10} ${e.count:6}')
	}
}
