// Rosetta Code: Multisplit - https://rosettacode.org/wiki/Multisplit
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md. (Rosetta Code's V entry finds the separators by scanning a character window and does not return their positions.)
fn multisplit(text string, sep []string) string {
	mut matches := []string{}
	mut lastmatch := 0
	mut i := 0
	for i < text.len {
		mut matched := false
		for j, s in sep {
			if text[i..].starts_with(s) {
				if i > lastmatch {
					matches << "'${text[lastmatch..i]}'"
				}
				matches << '(${j}, ${i})'
				i += s.len
				lastmatch = i
				matched = true
				break
			}
		}
		if !matched {
			i++
		}
	}
	if i > lastmatch {
		matches << "'${text[lastmatch..i]}'"
	}
	return '[' + matches.join(', ') + ']'
}

fn main() {
	println(multisplit('a!===b=!=c', ['==', '!=', '=']))
	println(multisplit('a!===b=!=c', ['!=', '==', '=']))
}
