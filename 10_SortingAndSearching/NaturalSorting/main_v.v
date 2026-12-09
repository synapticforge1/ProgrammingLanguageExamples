// Rosetta Code: Natural sorting - https://rosettacode.org/wiki/Natural_sorting
// Transliterated from main_py.py (rewritten for the shared test data; not derived from the Rosetta Code V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const acc = ["À", "A", "Á", "A", "Â", "A", "Ã", "A", "Ä", "A", "Å", "A", "Ç", "C", "È", "E", "É", "E", "Ê", "E", "Ë", "E", "Ì", "I", "Í", "I", "Î", "I", "Ï", "I", "Ñ", "N", "Ò", "O", "Ó", "O", "Ô", "O", "Õ", "O", "Ö", "O", "Ø", "O", "Ù", "U", "Ú", "U", "Û", "U", "Ü", "U", "Ý", "Y", "Ÿ", "Y", "à", "a", "á", "a", "â", "a", "ã", "a", "ä", "a", "å", "a", "ç", "c", "è", "e", "é", "e", "ê", "e", "ë", "e", "ì", "i", "í", "i", "î", "i", "ï", "i", "ñ", "n", "ò", "o", "ó", "o", "ô", "o", "õ", "o", "ö", "o", "ø", "o", "ù", "u", "ú", "u", "û", "u", "ü", "u", "ý", "y", "ÿ", "y"]
const lig = ['Æ', 'AE', 'Ĳ', 'IJ', 'Œ', 'OE', 'æ', 'ae', 'ĳ', 'ij', 'œ', 'oe']
const misc = ['ß', 'ss', 'ſ', 's', 'ʒ', 's']

fn replace_pairs(s string, p []string) string {
	mut r := s
	for i := 0; i < p.len; i += 2 {
		r = r.replace(p[i], p[i + 1])
	}
	return r
}

fn selector1(s string) string {
	return s.trim_left(' ')
}

fn selector2(s string) string {
	mut o := []u8{}
	for i, c in s {
		if c == ` ` && i + 1 < s.len && s[i + 1] == ` ` {
			continue
		}
		o << c
	}
	return o.bytestr()
}

fn selector3(s string) string {
	mut o := []u8{}
	for c in s {
		if c == ` ` || (c >= 9 && c <= 13) {
			o << ` `
		} else {
			o << c
		}
	}
	return o.bytestr()
}

fn selector4(s string) string {
	return s.to_lower()
}

fn selector5(s string) string {
	mut o := ''
	mut i := 0
	for i < s.len {
		if s[i].is_digit() {
			mut j := i
			for j < s.len && s[j].is_digit() {
				j++
			}
			o += '0'.repeat(20 - (j - i)) + s[i..j]
			i = j
		} else {
			o += s[i..i + 1]
			i++
		}
	}
	return o
}

fn selector6(s string) string {
	l := s.to_lower()
	for p in ['the ', 'an ', 'a '] {
		if l.starts_with(p) {
			return s[p.len..]
		}
	}
	return s
}

fn selector7(s string) string {
	return replace_pairs(s, acc).to_lower()
}

fn selector8(s string) string {
	return replace_pairs(s, lig)
}

fn selector9(s string) string {
	return replace_pairs(s, misc)
}

fn display(s string) string {
	return s.replace('\t', '\\t').replace('\n', '\\n').replace('\v', '\\u000b').replace('\f', '\\u000c').replace('\r', '\\r')
}

fn sorted_by(data []string, sel fn (string) string) []string {
	mut items := data.clone()
	// stable insertion sort on the selector keys
	for i in 1 .. items.len {
		cur := items[i]
		k := sel(cur)
		mut j := i - 1
		for j >= 0 && sel(items[j]) > k {
			items[j + 1] = items[j]
			j--
		}
		items[j + 1] = cur
	}
	return items
}

fn main() {
	lists := [
		['ignore leading spaces: 2-2', ' ignore leading spaces: 2-1', '  ignore leading spaces: 2+0', '   ignore leading spaces: 2+1'],
		['ignore m.a.s spaces: 2-2', 'ignore m.a.s  spaces: 2-1', 'ignore m.a.s   spaces: 2+0', 'ignore m.a.s    spaces: 2+1'],
		['Equiv. spaces: 3-3', 'Equiv.\rspaces: 3-2', 'Equiv.\fspaces: 3-1', 'Equiv.\vspaces: 3+0', 'Equiv.\nspaces: 3+1', 'Equiv.\tspaces: 3+2'],
		['cASE INDEPENENT: 3-2', 'caSE INDEPENENT: 3-1', 'casE INDEPENENT: 3+0', 'case INDEPENENT: 3+1'],
		['foo100bar99baz0.txt', 'foo100bar10baz0.txt', 'foo1000bar99baz10.txt', 'foo1000bar99baz9.txt'],
		['The Wind in the Willows', 'The 40th step more', 'The 39 steps', 'Wanda'],
		['Equiv. ý accents: 2-2', 'Equiv. Ý accents: 2-1', 'Equiv. y accents: 2+0', 'Equiv. Y accents: 2+1'],
		['Ĳ ligatured ij', 'no ligature'],
		['Start with an ʒ: 2-2', 'Start with an ſ: 2-1', 'Start with an ß: 2+0', 'Start with an s: 2+1'],
	]
	sels := [selector1, selector2, selector3, selector4, selector5, selector6, selector7, selector8, selector9]
	println("The 9 string lists, sorted 'naturally':\n")
	for i, data in lists {
		if i > 0 {
			println('')
		}
		for s in sorted_by(data, sels[i]) {
			println("'${if i == 2 { display(s) } else { s }}'")
		}
	}
}
