// Rosetta Code: Compiler/code generator - https://rosettacode.org/wiki/Compiler/code_generator
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. Reads rsc/input.txt when no file is given. See ATTRIBUTION.md.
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

FETCH :: 0
STORE :: 1
PUSH :: 2
ADD :: 3
JMP :: 18
JZ :: 19
PRTC :: 20
PRTS :: 21
PRTI :: 22
HALT :: 23

NODE_NAMES := [25]string{
	"Identifier", "String", "Integer", "Sequence", "If", "Prtc", "Prts", "Prti", "While", "Assign", "Negate", "Not",
	"Multiply", "Divide", "Mod", "Add", "Subtract", "Less", "LessEqual", "Greater", "GreaterEqual", "Equal",
	"NotEqual", "And", "Or",
}

// opcode for each node type (-1: none); binary operators are nodes 12..24, unary 10..11
NODE_OP := [25]int{-1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 16, 17, 5, 6, 7, 3, 4, 8, 10, 9, 11, 12, 13, 14, 15}

OP_NAMES := [24]string{
	"fetch", "store", "push", "add", "sub", "mul", "div", "mod", "lt", "gt", "le", "ge",
	"eq", "ne", "and", "or", "neg", "not", "jmp", "jz", "prtc", "prts", "prti", "halt",
}

// nodes live in one array; a child is an index, -1 means null
Tree :: struct {
	node_type: int,
	left:      int,
	right:     int,
	value:     string,
}

nodes: [dynamic]Tree
code: [dynamic]int
string_pool: [dynamic]string
globals: [dynamic]string
lines: []string
line_pos: int

fail :: proc(msg: string) {
	fmt.println(msg)
	os.exit(1)
}

make_node :: proc(node_type, left, right: int, value: string) -> int {
	append(&nodes, Tree{node_type, left, right, value})
	return len(nodes) - 1
}

emit_word :: proc(x: int) {
	for i in 0 ..< 4 {
		append(&code, (x >> uint(8 * i)) & 0xff)
	}
}

emit_word_at :: proc(at, n: int) {
	for i in 0 ..< 4 {
		code[at + i] = (n >> uint(8 * i)) & 0xff
	}
}

bytes_to_int :: proc(at: int) -> int {
	v: u32 = 0
	for i in 0 ..< 4 {
		v |= u32(code[at + i]) << uint(8 * i)
	}
	return int(i32(v))
}

hole :: proc() -> int {
	t := len(code)
	emit_word(0)
	return t
}

fetch_var_offset :: proc(name: string) -> int {
	for g, i in globals {
		if g == name {
			return i
		}
	}
	append(&globals, name)
	return len(globals) - 1
}

fetch_string_offset :: proc(s: string) -> int {
	for g, i in string_pool {
		if g == s {
			return i
		}
	}
	append(&string_pool, s)
	return len(string_pool) - 1
}

code_gen :: proc(xi: int) {
	if xi < 0 {
		return
	}
	x := nodes[xi]
	switch x.node_type {
	case ND_IDENT:
		append(&code, FETCH)
		emit_word(fetch_var_offset(x.value))
	case ND_INTEGER:
		append(&code, PUSH)
		n, _ := strconv.parse_int(x.value)
		emit_word(n)
	case ND_STRING:
		append(&code, PUSH)
		emit_word(fetch_string_offset(x.value))
	case ND_ASSIGN:
		n := fetch_var_offset(nodes[x.left].value)
		code_gen(x.right)
		append(&code, STORE)
		emit_word(n)
	case ND_IF:
		code_gen(x.left) // expr
		append(&code, JZ) // if false, jump
		p1 := hole() // make room for jump dest
		body := nodes[x.right]
		code_gen(body.left) // if true statements
		p2 := 0
		if body.right >= 0 {
			append(&code, JMP) // jump over else statements
			p2 = hole()
		}
		emit_word_at(p1, len(code) - p1)
		if body.right >= 0 {
			code_gen(body.right) // else statements
			emit_word_at(p2, len(code) - p2)
		}
	case ND_WHILE:
		p1 := len(code)
		code_gen(x.left)
		append(&code, JZ)
		p2 := hole()
		code_gen(x.right)
		append(&code, JMP) // jump back to the top
		emit_word(p1 - len(code))
		emit_word_at(p2, len(code) - p2)
	case ND_SEQUENCE:
		code_gen(x.left)
		code_gen(x.right)
	case ND_PRTC:
		code_gen(x.left)
		append(&code, PRTC)
	case ND_PRTI:
		code_gen(x.left)
		append(&code, PRTI)
	case ND_PRTS:
		code_gen(x.left)
		append(&code, PRTS)
	case:
		if x.node_type == ND_NEGATE || x.node_type == ND_NOT {
			code_gen(x.left)
			append(&code, NODE_OP[x.node_type])
		} else if x.node_type > ND_NOT {
			code_gen(x.left)
			code_gen(x.right)
			append(&code, NODE_OP[x.node_type])
		} else {
			fail(fmt.tprintf("error in code generator - found %d, expecting operator", x.node_type))
		}
	}
}

list_code :: proc() {
	fmt.printf("Datasize: %d Strings: %d\n", len(globals), len(string_pool))
	for s in string_pool {
		fmt.println(s)
	}
	pc := 0
	for pc < len(code) {
		fmt.printf("%4d ", pc)
		op := code[pc]
		pc += 1
		switch {
		case op == FETCH || op == STORE:
			fmt.printf("%s [%d]\n", OP_NAMES[op], bytes_to_int(pc))
			pc += 4
		case op == PUSH:
			fmt.printf("push  %d\n", bytes_to_int(pc))
			pc += 4
		case op == JMP:
			fmt.printf("jmp    (%d) %d\n", bytes_to_int(pc), pc + bytes_to_int(pc))
			pc += 4
		case op == JZ:
			fmt.printf("jz     (%d) %d\n", bytes_to_int(pc), pc + bytes_to_int(pc))
			pc += 4
		case op >= ADD && op <= HALT:
			fmt.println(OP_NAMES[op])
		case:
			fail(fmt.tprintf("list_code: Unknown opcode %d", op))
		}
	}
}

load_ast :: proc() -> int {
	line := ""
	if line_pos < len(lines) {
		line = lines[line_pos]
		line_pos += 1
	}
	line = strings.trim_space(line)
	sp := strings.index_byte(line, ' ')
	name := line if sp < 0 else line[:sp]
	if name == ";" {
		return -1
	}
	node_type := -1
	for n, t in NODE_NAMES {
		if n == name {
			node_type = t
		}
	}
	if node_type < 0 {
		fail(fmt.tprintf("Unknown token %s", name))
	}
	if sp >= 0 {
		return make_node(node_type, -1, -1, strings.trim_left_space(line[sp:]))
	}
	left := load_ast()
	right := load_ast()
	return make_node(node_type, left, right, "")
}

main :: proc() {
	in_name := len(os.args) > 1 ? os.args[1] : "rsc/input.txt"
	data, err := os.read_entire_file_from_path(in_name, context.allocator)
	if err != nil {
		fail("Can't open input")
		return
	}
	lines, _ = strings.split(string(data), "\n")
	root := load_ast()
	code_gen(root)
	append(&code, HALT)
	list_code()
}
