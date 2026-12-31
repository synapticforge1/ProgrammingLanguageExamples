// Rosetta Code: Compiler/Preprocessor - https://rosettacode.org/wiki/Compiler/Preprocessor
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads the file named by the first argument, else rsc/input.txt (D59). Line by line, with the same token rules as main_py.py;
// the debug flag and the output-file argument are left out (output goes to stdout).
package main

import "core:fmt"
import "core:os"
import "core:strings"

MAX_INCLUDE_DEPTH :: 5

Macro :: struct {
	params: []string,
	expr:   string,
}

constants: map[string]string
macros: map[string]Macro
output: strings.Builder

is_word :: proc(c: u8) -> bool {
	return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_'
}
is_ident_start :: proc(c: u8) -> bool {
	return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_'
}
is_param_char :: proc(c: u8) -> bool {
	return is_word(c) || c == '.' || c == ',' || c == ' ' || c == '\t'
}

fail :: proc(message: string) {
	fmt.eprintln(message)
	os.exit(1)
}

// #include "file" -> file name, or "" when the line is not an include
match_include :: proc(line: string) -> string {
	if !strings.has_prefix(line, "#include") {return ""}
	i, n := 8, len(line)
	if i >= n || (line[i] != ' ' && line[i] != '\t') {return ""}
	for i < n && (line[i] == ' ' || line[i] == '\t') {i += 1}
	if i >= n || line[i] != '"' {return ""}
	i += 1
	b := i
	if i >= n || !is_ident_start(line[i]) {return ""}
	for i < n && (is_word(line[i]) || line[i] == '.' || line[i] == '/') {i += 1}
	if i >= n || line[i] != '"' {return ""}
	name := line[b:i]
	i += 1
	for i < n && (line[i] == ' ' || line[i] == '\t') {i += 1}
	if i != n {return ""}
	return name
}

// #define NAME EXPR or #define NAME(PARAMS) EXPR
match_define :: proc(line: string) -> (name, params: string, has_params: bool, expr: string, ok: bool) {
	if !strings.has_prefix(line, "#define") {return}
	i, n := 7, len(line)
	if i >= n || (line[i] != ' ' && line[i] != '\t') {return}
	for i < n && (line[i] == ' ' || line[i] == '\t') {i += 1}
	if i >= n || !is_ident_start(line[i]) {return}
	b := i
	for i < n && is_word(line[i]) {i += 1}
	name = line[b:i]
	if i < n && line[i] == '(' {
		i += 1
		pb := i
		for i < n && is_param_char(line[i]) {i += 1}
		if i >= n || line[i] != ')' {return}
		params = line[pb:i]
		has_params = true
		i += 1
	}
	if i >= n || line[i] != ' ' {return}
	for i < n && line[i] == ' ' {i += 1}
	expr = line[i:]
	ok = true
	return
}

parse_parameters :: proc(params: string) -> []string {
	parts := strings.split(params, ",")
	for &p in parts {p = strings.trim_space(p)}
	return parts
}

// Writes text with each whole word replaced by the macro's argument (use_params) or the constant of that name.
map_words :: proc(sb: ^strings.Builder, text: string, params: []string, args: []string, use_params: bool) {
	i, n := 0, len(text)
	for i < n {
		if is_word(text[i]) {
			j := i
			for j < n && is_word(text[j]) {j += 1}
			w := text[i:j]
			rep := w
			if use_params {
				for k := len(params) - 1; k >= 0; k -= 1 {
					if params[k] == w {
						rep = args[k]
						break
					}
				}
			} else if c, found := constants[w]; found {
				rep = c
			}
			strings.write_string(sb, rep)
			i = j
		} else {
			strings.write_byte(sb, text[i])
			i += 1
		}
	}
}

expand_call :: proc(name, param_text, original: string) -> string {
	args := parse_parameters(param_text)
	m, found := macros[name]
	if !found || len(args) != len(m.params) {return original}
	body: strings.Builder
	map_words(&body, m.expr, m.params, args, true)
	res: strings.Builder
	map_words(&res, strings.to_string(body), nil, nil, false)
	return strings.to_string(res)
}

expand_literal :: proc(text: string) {
	n := len(text)
	i := 0
	for i < n {
		if text[i] == '#' {
			j := i + 1
			if j < n && is_ident_start(text[j]) {
				for j < n && is_word(text[j]) {j += 1}
				name := text[i + 1:j]
				if j < n && text[j] == '(' {
					j += 1
					b := j
					for j < n && is_param_char(text[j]) {j += 1}
					if j + 1 < n && text[j] == ')' && text[j + 1] == '#' {
						strings.write_string(&output, expand_call(name, text[b:j], text[i:j + 2]))
						i = j + 2
						continue
					}
				}
			}
			strings.write_byte(&output, '#')
			i += 1
		} else {
			strings.write_byte(&output, text[i])
			i += 1
		}
	}
}

read_text :: proc(name: string) -> string {
	data, err := os.read_entire_file_from_path(name, context.allocator)
	if err != nil {
		fail(fmt.tprintf("cannot read %s", name))
	}
	return string(data)
}

preprocess :: proc(source: string, depth: int) {
	lines := strings.split(source, "\n")
	ends_with_newline := strings.has_suffix(source, "\n")
	count := len(lines)
	if len(lines[count - 1]) == 0 {count -= 1}
	for n in 0 ..< count {
		line := lines[n]
		if inc := match_include(line); inc != "" {
			if depth + 1 > MAX_INCLUDE_DEPTH {fail("maximum include depth reached")}
			preprocess(read_text(inc), depth + 1)
			continue
		}
		if name, params, has_params, expr, ok := match_define(line); ok {
			if !has_params {
				if name in constants {fail(fmt.tprintf("illegal constant redefinition '%s'", name))}
				constants[name] = expr
			} else {
				if name in macros {fail(fmt.tprintf("illegal macro redefinition '%s'", name))}
				macros[name] = Macro{parse_parameters(params), expr}
			}
			continue
		}
		expand_literal(line)
		if n < count - 1 || ends_with_newline {strings.write_byte(&output, '\n')}
	}
}

main :: proc() {
	infile := len(os.args) > 1 ? os.args[1] : "rsc/input.txt"
	preprocess(read_text(infile), 0)
	fmt.print(strings.to_string(output))
}
