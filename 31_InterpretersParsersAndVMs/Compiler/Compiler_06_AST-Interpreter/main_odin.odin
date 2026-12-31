// Rosetta Code: Compiler/AST interpreter - https://rosettacode.org/wiki/Compiler/AST_interpreter
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"

ND_IDENT :: 0
ND_STRING :: 1
ND_INTEGER :: 2
ND_SEQUENCE :: 3
ND_IF :: 4
ND_PRTC :: 5
ND_PRTS :: 6
ND_PRTI :: 7
ND_WHILE :: 8
ND_ASSIGN :: 9
ND_NEGATE :: 10
ND_NOT :: 11
ND_MUL :: 12
ND_DIV :: 13
ND_MOD :: 14
ND_ADD :: 15
ND_SUB :: 16
ND_LSS :: 17
ND_LEQ :: 18
ND_GTR :: 19
ND_GEQ :: 20
ND_EQL :: 21
ND_NEQ :: 22
ND_AND :: 23
ND_OR :: 24

// Ordered like the node type numbers above
names := [25]string{
	"Identifier", "String", "Integer", "Sequence", "If", "Prtc", "Prts", "Prti", "While",
	"Assign", "Negate", "Not", "Multiply", "Divide", "Mod", "Add", "Subtract", "Less", "LessEqual",
	"Greater", "GreaterEqual", "Equal", "NotEqual", "And", "Or",
}

Tree :: struct {
	node_type: int,
	left:      ^Tree,
	right:     ^Tree,
	value:     int,
}

string_pool: [dynamic]string
global_names: [dynamic]string
global_values: [dynamic]int
lines: []string
line_no: int
out: strings.Builder

flush_out :: proc() {
	fmt.print(strings.to_string(out))
}

fail :: proc(msg: string) {
	flush_out()
	fmt.printf("error: %s\n", msg)
	os.exit(1)
}

b2i :: proc(b: bool) -> int {
	return 1 if b else 0
}

interp :: proc(x: ^Tree) -> int { // interpret the parse tree
	if x == nil {
		return 0
	}
	switch x.node_type {
	case ND_INTEGER:
		return x.value
	case ND_IDENT:
		return global_values[x.value]
	case ND_STRING:
		return x.value
	case ND_ASSIGN:
		v := interp(x.right)
		global_values[x.left.value] = v
		return v
	case ND_ADD:
		return interp(x.left) + interp(x.right)
	case ND_SUB:
		return interp(x.left) - interp(x.right)
	case ND_MUL:
		return interp(x.left) * interp(x.right)
	case ND_DIV:
		return interp(x.left) / interp(x.right)
	case ND_MOD:
		return interp(x.left) % interp(x.right)
	case ND_LSS:
		return b2i(interp(x.left) < interp(x.right))
	case ND_GTR:
		return b2i(interp(x.left) > interp(x.right))
	case ND_LEQ:
		return b2i(interp(x.left) <= interp(x.right))
	case ND_GEQ:
		return b2i(interp(x.left) >= interp(x.right))
	case ND_EQL:
		return b2i(interp(x.left) == interp(x.right))
	case ND_NEQ:
		return b2i(interp(x.left) != interp(x.right))
	case ND_AND:
		return b2i(interp(x.left) != 0 && interp(x.right) != 0)
	case ND_OR:
		return b2i(interp(x.left) != 0 || interp(x.right) != 0)
	case ND_NEGATE:
		return -interp(x.left)
	case ND_NOT:
		return b2i(interp(x.left) == 0)
	case ND_IF:
		if interp(x.left) != 0 {
			interp(x.right.left)
		} else {
			interp(x.right.right)
		}
		return 0
	case ND_WHILE:
		for interp(x.left) != 0 {
			interp(x.right)
		}
		return 0
	case ND_PRTC:
		strings.write_byte(&out, u8(interp(x.left)))
		return 0
	case ND_PRTI:
		strings.write_int(&out, interp(x.left))
		return 0
	case ND_PRTS:
		strings.write_string(&out, string_pool[interp(x.left)])
		return 0
	case ND_SEQUENCE:
		interp(x.left)
		interp(x.right)
		return 0
	}
	fail(fmt.tprintf("interp: unknown tree type %d", x.node_type))
	return 0
}

get_enum_value :: proc(name: string) -> int {
	for n, i in names {
		if n == name {
			return i
		}
	}
	fail(fmt.tprintf("Unknown token %s", name))
	return -1
}

fetch_string_offset :: proc(st: string) -> int {
	sb: strings.Builder
	for i := 1; i < len(st) - 1; i += 1 {
		if st[i] == '\\' && i + 2 < len(st) && st[i + 1] == 'n' {
			strings.write_byte(&sb, '\n')
			i += 1
		} else if st[i] == '\\' && i + 2 < len(st) && st[i + 1] == '\\' {
			strings.write_byte(&sb, '\\')
			i += 1
		} else {
			strings.write_byte(&sb, st[i])
		}
	}
	s := strings.to_string(sb)
	for p, i in string_pool {
		if p == s {
			return i
		}
	}
	append(&string_pool, s)
	return len(string_pool) - 1
}

fetch_var_offset :: proc(name: string) -> int {
	for n, i in global_names {
		if n == name {
			return i
		}
	}
	append(&global_names, name)
	append(&global_values, 0)
	return len(global_names) - 1
}

load_ast :: proc() -> ^Tree {
	if line_no >= len(lines) {
		return nil
	}
	yytext := strings.trim_right_space(lines[line_no])
	line_no += 1

	// get first token
	sp := strings.index_byte(yytext, ' ')
	tok := yytext if sp < 0 else yytext[:sp]
	if tok[0] == ';' {
		return nil
	}
	node_type := get_enum_value(tok)

	// if there is extra data, get it
	p := "" if sp < 0 else strings.trim_space(yytext[sp:])
	t := new(Tree)
	t.node_type = node_type
	if len(p) > 0 {
		switch node_type {
		case ND_IDENT:
			t.value = fetch_var_offset(p)
		case ND_INTEGER:
			t.value, _ = strconv.parse_int(p)
		case ND_STRING:
			t.value = fetch_string_offset(p)
		case:
			fail(fmt.tprintf("Unknown node type: %s", p))
		}
		return t
	}

	t.left = load_ast()
	t.right = load_ast()
	return t
}

main :: proc() {
	fn := "rsc/input.txt"
	if len(os.args) > 1 {
		fn = os.args[1]
	}
	data, err := os.read_entire_file_from_path(fn, context.allocator)
	if err != nil {
		fail(fmt.tprintf("Can't open %s", fn))
	}
	lines = strings.split(string(data), "\n")
	interp(load_ast())
	flush_out()
}
