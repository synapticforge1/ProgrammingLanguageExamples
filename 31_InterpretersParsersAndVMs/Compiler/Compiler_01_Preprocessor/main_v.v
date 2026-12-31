// Rosetta Code: Compiler/Preprocessor - https://rosettacode.org/wiki/Compiler/Preprocessor
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads the file named by the first argument, else rsc/input.txt (D59). Line by line, with the same token rules as main_py.py;
// the debug flag and the output-file argument are left out (output goes to stdout).
import os

const max_include_depth = 5

struct Macro {
	params []string
	expr   string
}

struct Define {
	name   string
	params ?string
	expr   string
}

struct State {
mut:
	constants map[string]string
	macros    map[string]Macro
	out       string
}

fn is_word(c u8) bool {
	return (c >= `a` && c <= `z`) || (c >= `A` && c <= `Z`) || (c >= `0` && c <= `9`) || c == `_`
}

fn is_ident_start(c u8) bool {
	return (c >= `a` && c <= `z`) || (c >= `A` && c <= `Z`) || c == `_`
}

fn is_param_char(c u8) bool {
	return is_word(c) || c == `.` || c == `,` || c == ` ` || c == `\t`
}

fn fail(message string) {
	eprintln(message)
	exit(1)
}

// #include "file" -> file name, or none
fn match_include(line string) ?string {
	if !line.starts_with('#include') {
		return none
	}
	mut i := 8
	if i >= line.len || (line[i] != ` ` && line[i] != `\t`) {
		return none
	}
	for i < line.len && (line[i] == ` ` || line[i] == `\t`) {
		i++
	}
	if i >= line.len || line[i] != `"` {
		return none
	}
	i++
	b := i
	if i >= line.len || !is_ident_start(line[i]) {
		return none
	}
	for i < line.len && (is_word(line[i]) || line[i] == `.` || line[i] == `/`) {
		i++
	}
	if i >= line.len || line[i] != `"` {
		return none
	}
	name := line[b..i]
	i++
	for i < line.len && (line[i] == ` ` || line[i] == `\t`) {
		i++
	}
	if i != line.len {
		return none
	}
	return name
}

// #define NAME EXPR or #define NAME(PARAMS) EXPR
fn match_define(line string) ?Define {
	if !line.starts_with('#define') {
		return none
	}
	mut i := 7
	n := line.len
	if i >= n || (line[i] != ` ` && line[i] != `\t`) {
		return none
	}
	for i < n && (line[i] == ` ` || line[i] == `\t`) {
		i++
	}
	if i >= n || !is_ident_start(line[i]) {
		return none
	}
	b := i
	for i < n && is_word(line[i]) {
		i++
	}
	name := line[b..i]
	mut params := ?string(none)
	if i < n && line[i] == `(` {
		i++
		pb := i
		for i < n && is_param_char(line[i]) {
			i++
		}
		if i >= n || line[i] != `)` {
			return none
		}
		params = line[pb..i]
		i++
	}
	if i >= n || line[i] != ` ` {
		return none
	}
	for i < n && line[i] == ` ` {
		i++
	}
	return Define{
		name:   name
		params: params
		expr:   line[i..]
	}
}

fn parse_parameters(params string) []string {
	return params.split(',').map(it.trim_space())
}

// Appends text with each whole word replaced by the macro's argument (when params is given) or the constant of that name.
fn map_words(st &State, text string, params []string, args []string, use_params bool) string {
	mut res := ''
	mut i := 0
	for i < text.len {
		if is_word(text[i]) {
			mut j := i
			for j < text.len && is_word(text[j]) {
				j++
			}
			w := text[i..j]
			mut rep := w
			if use_params {
				mut k := params.len
				for k > 0 {
					k--
					if params[k] == w {
						rep = args[k]
						break
					}
				}
			} else if w in st.constants {
				rep = st.constants[w]
			}
			res += rep
			i = j
		} else {
			res += text[i..i + 1]
			i++
		}
	}
	return res
}

fn expand_call(st &State, name string, param_text string, original string) string {
	args := parse_parameters(param_text)
	m := st.macros[name] or { return original }
	if args.len != m.params.len {
		return original
	}
	body := map_words(st, m.expr, m.params, args, true)
	return map_words(st, body, []string{}, []string{}, false)
}

fn expand_literal(st &State, text string) string {
	mut res := ''
	n := text.len
	mut i := 0
	for i < n {
		if text[i] == `#` {
			mut j := i + 1
			if j < n && is_ident_start(text[j]) {
				for j < n && is_word(text[j]) {
					j++
				}
				name := text[i + 1..j]
				if j < n && text[j] == `(` {
					j++
					b := j
					for j < n && is_param_char(text[j]) {
						j++
					}
					if j + 1 < n && text[j] == `)` && text[j + 1] == `#` {
						res += expand_call(st, name, text[b..j], text[i..j + 2])
						i = j + 2
						continue
					}
				}
			}
			res += '#'
			i++
		} else {
			res += text[i..i + 1]
			i++
		}
	}
	return res
}

fn preprocess(mut st State, source string, depth int) {
	mut lines := source.split('\n')
	ends_with_newline := source.ends_with('\n')
	if lines.last().len == 0 {
		lines.delete_last()
	}
	for n, line in lines {
		if inc := match_include(line) {
			if depth + 1 > max_include_depth {
				fail('maximum include depth reached')
			}
			text := os.read_file(inc) or {
				fail('cannot read ${inc}')
				''
			}
			preprocess(mut st, text, depth + 1)
			continue
		}
		if def := match_define(line) {
			if p := def.params {
				if def.name in st.macros {
					fail("illegal macro redefinition '${def.name}'")
				}
				st.macros[def.name] = Macro{
					params: parse_parameters(p)
					expr:   def.expr
				}
			} else {
				if def.name in st.constants {
					fail("illegal constant redefinition '${def.name}'")
				}
				st.constants[def.name] = def.expr
			}
			continue
		}
		st.out += expand_literal(st, line)
		if n < lines.len - 1 || ends_with_newline {
			st.out += '\n'
		}
	}
}

fn main() {
	infile := if os.args.len > 1 { os.args[1] } else { 'rsc/input.txt' }
	source := os.read_file(infile) or {
		fail('cannot read ${infile}')
		''
	}
	mut st := State{}
	preprocess(mut st, source, 0)
	print(st.out)
}
