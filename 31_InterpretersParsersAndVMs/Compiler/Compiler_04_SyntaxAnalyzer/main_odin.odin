// Rosetta Code: Compiler/Syntax analyzer - https://rosettacode.org/wiki/Compiler/syntax_analyzer
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. Reads rsc/input.txt when no file is given. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"
import "core:strings"

TK_EOI :: 0
TK_SUB :: 5
TK_ADD :: 4
TK_NEGATE :: 6
TK_NOT :: 7
TK_ASSIGN :: 14
TK_IF :: 17
TK_ELSE :: 18
TK_WHILE :: 19
TK_PRINT :: 20
TK_PUTC :: 21
TK_LPAREN :: 22
TK_RPAREN :: 23
TK_LBRACE :: 24
TK_RBRACE :: 25
TK_SEMI :: 26
TK_COMMA :: 27
TK_IDENT :: 28
TK_INTEGER :: 29
TK_STRING :: 30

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

TOKEN_NAMES := [31]string{
	"End_of_input", "Op_multiply", "Op_divide", "Op_mod", "Op_add", "Op_subtract", "Op_negate", "Op_not", "Op_less",
	"Op_lessequal", "Op_greater", "Op_greaterequal", "Op_equal", "Op_notequal", "Op_assign", "Op_and", "Op_or",
	"Keyword_if", "Keyword_else", "Keyword_while", "Keyword_print", "Keyword_putc", "LeftParen", "RightParen",
	"LeftBrace", "RightBrace", "Semicolon", "Comma", "Identifier", "Integer", "String",
}

NODE_NAMES := [25]string{
	"Identifier", "String", "Integer", "Sequence", "If", "Prtc", "Prts", "Prti", "While", "Assign", "Negate", "Not",
	"Multiply", "Divide", "Mod", "Add", "Subtract", "Less", "LessEqual", "Greater", "GreaterEqual", "Equal",
	"NotEqual", "And", "Or",
}

// precedence per token (-1: not an operator); binary operators are 4..13, unary ones 14
PRECEDENCE := [31]int{
	-1, 13, 13, 13, 12, 12, 14, 14, 10, 10, 10, 10, 9, 9, -1, 5, 4,
	-1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
}
// node type made for each binary operator token
BINARY_NODE := [17]int{-1, 12, 13, 14, 15, 16, -1, -1, 17, 18, 19, 20, 21, 22, -1, 23, 24}

Token :: struct {
	tok:     int,
	err_ln:  int,
	err_col: int,
	text:    string,
}

// nodes live in one array; a child is an index, -1 means null
Tree :: struct {
	node_type: int,
	left:      int,
	right:     int,
	value:     string,
}

tokens: [dynamic]Token
nodes: [dynamic]Tree
pos: int
token: Token

is_binary :: proc(t: int) -> bool {
	return PRECEDENCE[t] >= 4 && PRECEDENCE[t] <= 13
}

report_error :: proc(line, col: int, msg: string) {
	fmt.eprintfln("(%d, %d) error : %s", line, col, msg)
	os.exit(1)
}

is_ws :: proc(c: u8) -> bool {
	return c == ' ' || c == '\t' || c == '\r'
}

to_int :: proc(s: string) -> int {
	v := 0
	for c in transmute([]u8)s {
		v = v * 10 + int(c - '0')
	}
	return v
}

load_tokens :: proc(text: string) {
	rest_text := text
	for raw in strings.split_lines_iterator(&rest_text) {
		line := strings.trim_space(raw)
		if len(line) == 0 {
			continue
		}
		// {lineno} {colno} token optional, separated by runs of spaces
		f: [3]string
		i := 0
		for k in 0 ..< 3 {
			for i < len(line) && is_ws(line[i]) {
				i += 1
			}
			start := i
			for i < len(line) && !is_ws(line[i]) {
				i += 1
			}
			f[k] = line[start:i]
		}
		for i < len(line) && is_ws(line[i]) {
			i += 1
		}
		tok := -1
		for t in 0 ..< 31 {
			if TOKEN_NAMES[t] == f[2] {
				tok = t
			}
		}
		if tok < 0 {
			report_error(0, 0, "Unknown token")
		}
		append(&tokens, Token{tok, to_int(f[0]), to_int(f[1]), line[i:]})
	}
}

get_tok :: proc() {
	if pos < len(tokens) {
		token = tokens[pos]
		pos += 1
	} else {
		token = Token{TK_EOI, 0, 0, ""}
	}
}

make_node :: proc(type, left, right: int) -> int {
	append(&nodes, Tree{type, left, right, ""})
	return len(nodes) - 1
}

make_leaf :: proc(type: int, value: string) -> int {
	append(&nodes, Tree{type, -1, -1, value})
	return len(nodes) - 1
}

expect :: proc(msg: string, s: int) {
	if token.tok == s {
		get_tok()
		return
	}
	report_error(token.err_ln, token.err_col, fmt.tprintf("%s: Expecting '%s', found '%s'", msg, TOKEN_NAMES[s], TOKEN_NAMES[token.tok]))
}

expr :: proc(p: int) -> int {
	x := -1
	if token.tok == TK_LPAREN {
		x = paren_expr()
	} else if token.tok == TK_SUB || token.tok == TK_ADD {
		op := token.tok
		get_tok()
		node := expr(PRECEDENCE[TK_NEGATE])
		x = make_node(ND_NEGATE, node, -1) if op == TK_SUB else node
	} else if token.tok == TK_NOT {
		get_tok()
		node := expr(PRECEDENCE[TK_NOT])
		x = make_node(ND_NOT, node, -1)
	} else if token.tok == TK_IDENT {
		x = make_leaf(ND_IDENT, token.text)
		get_tok()
	} else if token.tok == TK_INTEGER {
		x = make_leaf(ND_INTEGER, token.text)
		get_tok()
	} else {
		report_error(token.err_ln, token.err_col, fmt.tprintf("Expecting a primary, found: %s", TOKEN_NAMES[token.tok]))
	}
	for is_binary(token.tok) && PRECEDENCE[token.tok] >= p {
		op := token.tok
		get_tok()
		node := expr(PRECEDENCE[op] + 1)
		x = make_node(BINARY_NODE[op], x, node)
	}
	return x
}

paren_expr :: proc() -> int {
	expect("parenExpr", TK_LPAREN)
	t := expr(0)
	expect("parenExpr", TK_RPAREN)
	return t
}

stmt :: proc() -> int {
	t := -1
	if token.tok == TK_IF {
		get_tok()
		e := paren_expr()
		s := stmt()
		s2 := -1
		if token.tok == TK_ELSE {
			get_tok()
			s2 = stmt()
		}
		inner := make_node(ND_IF, s, s2)
		t = make_node(ND_IF, e, inner)
	} else if token.tok == TK_PUTC {
		get_tok()
		e := paren_expr()
		t = make_node(ND_PRTC, e, -1)
		expect("Putc", TK_SEMI)
	} else if token.tok == TK_PRINT {
		get_tok()
		expect("Print", TK_LPAREN)
		for {
			e: int
			if token.tok == TK_STRING {
				leaf := make_leaf(ND_STRING, token.text)
				e = make_node(ND_PRTS, leaf, -1)
				get_tok()
			} else {
				x := expr(0)
				e = make_node(ND_PRTI, x, -1)
			}
			t = make_node(ND_SEQUENCE, t, e)
			if token.tok != TK_COMMA {
				break
			}
			get_tok()
		}
		expect("Print", TK_RPAREN)
		expect("Print", TK_SEMI)
	} else if token.tok == TK_SEMI {
		get_tok()
	} else if token.tok == TK_IDENT {
		v := make_leaf(ND_IDENT, token.text)
		get_tok()
		expect("assign", TK_ASSIGN)
		e := expr(0)
		t = make_node(ND_ASSIGN, v, e)
		expect("assign", TK_SEMI)
	} else if token.tok == TK_WHILE {
		get_tok()
		e := paren_expr()
		s := stmt()
		t = make_node(ND_WHILE, e, s)
	} else if token.tok == TK_LBRACE {
		get_tok()
		for token.tok != TK_RBRACE && token.tok != TK_EOI {
			s := stmt()
			t = make_node(ND_SEQUENCE, t, s)
		}
		expect("Lbrace", TK_RBRACE)
	} else if token.tok == TK_EOI {
	} else {
		report_error(token.err_ln, token.err_col, fmt.tprintf("expecting start of statement, found '%s'", TOKEN_NAMES[token.tok]))
	}
	return t
}

parse :: proc() -> int {
	t := -1
	get_tok()
	for {
		s := stmt()
		t = make_node(ND_SEQUENCE, t, s)
		if token.tok == TK_EOI {
			break
		}
	}
	return t
}

prt_ast :: proc(t: int) {
	if t < 0 {
		fmt.println(";")
		return
	}
	n := nodes[t]
	if n.node_type == ND_IDENT || n.node_type == ND_INTEGER || n.node_type == ND_STRING {
		fmt.printfln("%-14s%s", NODE_NAMES[n.node_type], n.value)
	} else {
		fmt.println(NODE_NAMES[n.node_type])
		prt_ast(n.left)
		prt_ast(n.right)
	}
}

main :: proc() {
	in_name := os.args[1] if len(os.args) > 1 else "rsc/input.txt"
	data, err := os.read_entire_file_from_path(in_name, context.allocator)
	if err != nil {
		report_error(0, 0, "Can't open input")
	}
	load_tokens(string(data))
	prt_ast(parse())
}
