// Rosetta Code: Compiler/Simple file inclusion pre processor - https://rosettacode.org/wiki/Compiler/Simple_file_inclusion_pre_processor
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Syntax: include("file") with whitespace on both sides; one pass, no nested includes (hand-written scan). Reads os.args[1] or rsc/input.txt.
import os

fn is_space(c u8) bool {
	return c == ` ` || c == `\t` || c == `\n` || c == `\r` || c == 0x0b || c == 0x0c
}

fn main() {
	infile := if os.args.len > 1 { os.args[1] } else { 'rsc/input.txt' }
	text := os.read_file(infile) or {
		eprintln('Error opening input file')
		exit(1)
	}
	key := 'include("'
	mut output := ''
	mut pos := 0
	mut s := 1
	for s <= text.len {
		idx := text.index_after(key, s) or { break }
		s = idx + 1
		if !is_space(text[idx - 1]) {
			continue
		}
		j := idx + key.len
		k := text.index_after('"', j) or { break }
		if k == j || k + 2 >= text.len || text[k + 1] != `)` || !is_space(text[k + 2]) {
			continue
		}
		output += text[pos..idx]
		name := text[j..k]
		if content := os.read_file(name) {
			output += content + text[k + 2..k + 3]
		} else {
			eprintln('Warning: unable to open ${name}')
			output += text[idx..k + 3]
		}
		pos = k + 3
		s = pos + 1
	}
	output += text[pos..]
	print(output)
}
