// Rosetta Code: S-expressions - https://rosettacode.org/wiki/S-expressions
// Transliterated from main_py.py (Rosetta Code has no Odin solution); the tokenizer is written by hand instead of with a regex. Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strconv"
import "core:strings"

Kind :: enum {
	List,
	Str,
	Num, // text holds the printed number
}

// A parsed value: a list (items), a string or a number (text).
Sexp :: struct {
	kind:  Kind,
	text:  string,
	items: [dynamic]^Sexp,
}

is_space :: proc(c: u8) -> bool {
	return c == ' ' || (c >= 9 && c <= 13)
}

is_digit :: proc(c: u8) -> bool {
	return c >= '0' && c <= '9'
}

// -?\d+(\.\d+)?
is_number :: proc(t: string) -> bool {
	i := 0
	n := len(t)
	if i < n && t[i] == '-' {
		i += 1
	}
	d0 := i
	for i < n && is_digit(t[i]) {
		i += 1
	}
	if i == d0 {
		return false
	}
	if i == n {
		return true
	}
	if t[i] != '.' {
		return false
	}
	i += 1
	d1 := i
	for i < n && is_digit(t[i]) {
		i += 1
	}
	return i > d1 && i == n
}

new_node :: proc(kind: Kind, text: string = "") -> ^Sexp {
	e := new(Sexp)
	e.kind = kind
	e.text = text
	return e
}

parse_sexp :: proc(s: string) -> ^Sexp {
	stack: [dynamic]^Sexp
	cur := new_node(.List)
	i := 0
	n := len(s)
	for i < n {
		c := s[i]
		close := -1
		if c == '"' {
			close = strings.index_byte(s[i + 1:], '"')
		}
		if is_space(c) {
			i += 1
		} else if c == '(' {
			append(&stack, cur)
			cur = new_node(.List)
			i += 1
		} else if c == ')' {
			assert(len(stack) > 0, "Trouble with nesting of brackets")
			tmpout := cur
			cur = pop(&stack)
			append(&cur.items, tmpout)
			i += 1
		} else if close >= 0 {
			append(&cur.items, new_node(.Str, s[i + 1:i + 1 + close]))
			i += close + 2
		} else {
			j := i
			for j < n && !is_space(s[j]) && s[j] != '(' && s[j] != ')' {
				j += 1
			}
			tok := s[i:j]
			if is_number(tok) {
				v, _ := strconv.parse_f64(tok)
				text: string
				if v == f64(i64(v)) {
					text = fmt.aprintf("%d", i64(v))
				} else {
					text = fmt.aprintf("%v", v)
				}
				append(&cur.items, new_node(.Num, text))
			} else {
				append(&cur.items, new_node(.Str, tok))
			}
			i = j
		}
	}
	assert(len(stack) == 0, "Trouble with nesting of brackets")
	return cur.items[0]
}

// The parsed list as Python prints it: strings in single quotes, numbers bare.
repr_sexp :: proc(b: ^strings.Builder, e: ^Sexp) {
	switch e.kind {
	case .List:
		strings.write_string(b, "[")
		for x, k in e.items {
			if k > 0 {
				strings.write_string(b, ", ")
			}
			repr_sexp(b, x)
		}
		strings.write_string(b, "]")
	case .Str:
		fmt.sbprintf(b, "'%s'", e.text)
	case .Num:
		strings.write_string(b, e.text)
	}
}

print_sexp :: proc(b: ^strings.Builder, e: ^Sexp) {
	switch e.kind {
	case .List:
		strings.write_string(b, "(")
		for x, k in e.items {
			if k > 0 {
				strings.write_string(b, " ")
			}
			print_sexp(b, x)
		}
		strings.write_string(b, ")")
	case .Str:
		quote := false
		for ch in transmute([]u8)e.text {
			if is_space(ch) || ch == '(' || ch == ')' {
				quote = true
			}
		}
		if quote {
			fmt.sbprintf(b, "\"%s\"", e.text)
		} else {
			strings.write_string(b, e.text)
		}
	case .Num:
		strings.write_string(b, e.text)
	}
}

main :: proc() {
	sexp :: " ( ( data \"quoted data\" 123 4.5)\n         (data (123 (4.5) \"(more\" \"data)\")))"

	shown, _ := strings.replace_all(sexp, "\n", "\\n")
	fmt.printf("Input S-expression: '%s'\n", shown)
	parsed := parse_sexp(sexp)

	b1: strings.Builder
	repr_sexp(&b1, parsed)
	fmt.printf("\nParsed to Python: %s\n", strings.to_string(b1))

	b2: strings.Builder
	print_sexp(&b2, parsed)
	fmt.printf("\nThen back to: '%s'\n", strings.to_string(b2))
}
