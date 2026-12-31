// Rosetta Code: Compiler/Simple file inclusion pre processor - https://rosettacode.org/wiki/Compiler/Simple_file_inclusion_pre_processor
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Syntax: include("file") with whitespace on both sides; one pass, no nested includes (hand-written scan). Reads os.args[1] or rsc/input.txt.
package main

import "core:fmt"
import "core:os"
import "core:strings"

is_space :: proc(c: u8) -> bool {
	return c == ' ' || c == '\t' || c == '\n' || c == '\r' || c == 0x0b || c == 0x0c
}

main :: proc() {
	infile := len(os.args) > 1 ? os.args[1] : "rsc/input.txt"
	data, err := os.read_entire_file_from_path(infile, context.allocator)
	if err != nil {
		fmt.eprintln("Error opening input file")
		os.exit(1)
	}
	text := string(data)
	key :: "include(\""
	output: strings.Builder
	pos := 0
	s := 1
	for s <= len(text) {
		rel := strings.index(text[s:], key)
		if rel < 0 {break}
		idx := s + rel
		s = idx + 1
		if !is_space(text[idx - 1]) {continue}
		j := idx + len(key)
		relk := strings.index_byte(text[j:], '"')
		if relk < 0 {break}
		k := j + relk
		if k == j || k + 2 >= len(text) || text[k + 1] != ')' || !is_space(text[k + 2]) {continue}
		strings.write_string(&output, text[pos:idx])
		name := text[j:k]
		content, cerr := os.read_entire_file_from_path(name, context.allocator)
		if cerr != nil {
			fmt.eprintln("Warning: unable to open", name)
			strings.write_string(&output, text[idx:k + 3])
		} else {
			strings.write_string(&output, string(content))
			strings.write_string(&output, text[k + 2:k + 3])
		}
		pos = k + 3
		s = pos + 1
	}
	strings.write_string(&output, text[pos:])
	fmt.print(strings.to_string(output))
}
