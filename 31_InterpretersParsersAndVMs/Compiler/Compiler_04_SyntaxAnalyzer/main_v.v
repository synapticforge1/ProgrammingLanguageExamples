// Rosetta Code: Compiler/Syntax analyzer - https://rosettacode.org/wiki/Compiler/syntax_analyzer
// Transliterated from main_go.go (Rosetta Code has no V solution). Task text: GFDL 1.3. Reads rsc/input.txt when no file is given. See ATTRIBUTION.md.
module main

import os

const tk_eoi = 0
const tk_mul = 1
const tk_sub = 5
const tk_add = 4
const tk_negate = 6
const tk_not = 7
const tk_assign = 14
const tk_if = 17
const tk_else = 18
const tk_while = 19
const tk_print = 20
const tk_putc = 21
const tk_lparen = 22
const tk_rparen = 23
const tk_lbrace = 24
const tk_rbrace = 25
const tk_semi = 26
const tk_comma = 27
const tk_ident = 28
const tk_integer = 29
const tk_string = 30

const nd_ident = 0
const nd_string = 1
const nd_integer = 2
const nd_sequence = 3
const nd_if = 4
const nd_prtc = 5
const nd_prts = 6
const nd_prti = 7
const nd_while = 8
const nd_assign = 9
const nd_negate = 10
const nd_not = 11

const token_names = ['End_of_input', 'Op_multiply', 'Op_divide', 'Op_mod', 'Op_add', 'Op_subtract', 'Op_negate',
	'Op_not', 'Op_less', 'Op_lessequal', 'Op_greater', 'Op_greaterequal', 'Op_equal', 'Op_notequal', 'Op_assign',
	'Op_and', 'Op_or', 'Keyword_if', 'Keyword_else', 'Keyword_while', 'Keyword_print', 'Keyword_putc', 'LeftParen',
	'RightParen', 'LeftBrace', 'RightBrace', 'Semicolon', 'Comma', 'Identifier', 'Integer', 'String']

const node_names = ['Identifier', 'String', 'Integer', 'Sequence', 'If', 'Prtc', 'Prts', 'Prti', 'While', 'Assign',
	'Negate', 'Not', 'Multiply', 'Divide', 'Mod', 'Add', 'Subtract', 'Less', 'LessEqual', 'Greater', 'GreaterEqual',
	'Equal', 'NotEqual', 'And', 'Or']

// precedence per token (-1: not an operator); binary operators are 4..13, unary ones 14
const precedence = [-1, 13, 13, 13, 12, 12, 14, 14, 10, 10, 10, 10, 9, 9, -1, 5, 4, -1, -1, -1, -1, -1, -1, -1, -1,
	-1, -1, -1, -1, -1, -1]
// node type made for each binary operator token
const binary_node = [-1, 12, 13, 14, 15, 16, -1, -1, 17, 18, 19, 20, 21, 22, -1, 23, 24]

fn is_binary(t int) bool {
	return precedence[t] >= 4 && precedence[t] <= 13
}

struct Token {
	tok     int
	err_ln  int
	err_col int
	text    string
}

// nodes live in one array; a child is an index, -1 means null
struct Tree {
	node_type int
	left      int
	right     int
	value     string
}

struct Parser {
mut:
	tokens []Token
	pos    int
	token  Token
	nodes  []Tree
}

fn report_error(line int, col int, msg string) {
	eprintln('(${line}, ${col}) error : ${msg}')
	exit(1)
}

fn (mut p Parser) load_tokens(text string) {
	for raw in text.split('\n') {
		line := raw.trim_right(' \t\r')
		if line.trim_space() == '' {
			continue
		}
		// {lineno} {colno} token optional, separated by runs of spaces
		mut rest := line.trim_left(' \t')
		mut f := []string{}
		for _ in 0 .. 3 {
			rest = rest.trim_left(' \t')
			i := rest.index_any(' \t')
			if i < 0 {
				f << rest
				rest = ''
			} else {
				f << rest[..i]
				rest = rest[i..]
			}
		}
		rest = rest.trim_left(' \t')
		tok := token_names.index(f[2])
		if tok < 0 {
			report_error(0, 0, 'Unknown token ${f[2]}')
		}
		p.tokens << Token{tok, f[0].int(), f[1].int(), rest}
	}
}

fn (mut p Parser) get_tok() {
	if p.pos < p.tokens.len {
		p.token = p.tokens[p.pos]
		p.pos++
	} else {
		p.token = Token{tk_eoi, 0, 0, ''}
	}
}

fn (mut p Parser) make_node(typ int, left int, right int) int {
	p.nodes << Tree{typ, left, right, ''}
	return p.nodes.len - 1
}

fn (mut p Parser) make_leaf(typ int, value string) int {
	p.nodes << Tree{typ, -1, -1, value}
	return p.nodes.len - 1
}

fn (mut p Parser) expect(msg string, s int) {
	if p.token.tok == s {
		p.get_tok()
		return
	}
	report_error(p.token.err_ln, p.token.err_col, "${msg}: Expecting '${token_names[s]}', found '${token_names[p.token.tok]}'")
}

fn (mut p Parser) expr(prec int) int {
	mut x := -1
	match p.token.tok {
		tk_lparen {
			x = p.paren_expr()
		}
		tk_sub, tk_add {
			op := p.token.tok
			p.get_tok()
			node := p.expr(precedence[tk_negate])
			x = if op == tk_sub { p.make_node(nd_negate, node, -1) } else { node }
		}
		tk_not {
			p.get_tok()
			x = p.make_node(nd_not, p.expr(precedence[tk_not]), -1)
		}
		tk_ident {
			x = p.make_leaf(nd_ident, p.token.text)
			p.get_tok()
		}
		tk_integer {
			x = p.make_leaf(nd_integer, p.token.text)
			p.get_tok()
		}
		else {
			report_error(p.token.err_ln, p.token.err_col, 'Expecting a primary, found: ${token_names[p.token.tok]}')
		}
	}
	for is_binary(p.token.tok) && precedence[p.token.tok] >= prec {
		op := p.token.tok
		p.get_tok()
		node := p.expr(precedence[op] + 1)
		x = p.make_node(binary_node[op], x, node)
	}
	return x
}

fn (mut p Parser) paren_expr() int {
	p.expect('parenExpr', tk_lparen)
	t := p.expr(0)
	p.expect('parenExpr', tk_rparen)
	return t
}

fn (mut p Parser) stmt() int {
	mut t := -1
	match p.token.tok {
		tk_if {
			p.get_tok()
			e := p.paren_expr()
			s := p.stmt()
			mut s2 := -1
			if p.token.tok == tk_else {
				p.get_tok()
				s2 = p.stmt()
			}
			inner := p.make_node(nd_if, s, s2)
			t = p.make_node(nd_if, e, inner)
		}
		tk_putc {
			p.get_tok()
			e := p.paren_expr()
			t = p.make_node(nd_prtc, e, -1)
			p.expect('Putc', tk_semi)
		}
		tk_print {
			p.get_tok()
			p.expect('Print', tk_lparen)
			for {
				mut e := -1
				if p.token.tok == tk_string {
					leaf := p.make_leaf(nd_string, p.token.text)
					e = p.make_node(nd_prts, leaf, -1)
					p.get_tok()
				} else {
					x := p.expr(0)
					e = p.make_node(nd_prti, x, -1)
				}
				t = p.make_node(nd_sequence, t, e)
				if p.token.tok != tk_comma {
					break
				}
				p.get_tok()
			}
			p.expect('Print', tk_rparen)
			p.expect('Print', tk_semi)
		}
		tk_semi {
			p.get_tok()
		}
		tk_ident {
			v := p.make_leaf(nd_ident, p.token.text)
			p.get_tok()
			p.expect('assign', tk_assign)
			e := p.expr(0)
			t = p.make_node(nd_assign, v, e)
			p.expect('assign', tk_semi)
		}
		tk_while {
			p.get_tok()
			e := p.paren_expr()
			s := p.stmt()
			t = p.make_node(nd_while, e, s)
		}
		tk_lbrace {
			p.get_tok()
			for p.token.tok != tk_rbrace && p.token.tok != tk_eoi {
				s := p.stmt()
				t = p.make_node(nd_sequence, t, s)
			}
			p.expect('Lbrace', tk_rbrace)
		}
		tk_eoi {}
		else {
			report_error(p.token.err_ln, p.token.err_col, "expecting start of statement, found '${token_names[p.token.tok]}'")
		}
	}
	return t
}

fn (mut p Parser) parse() int {
	mut t := -1
	p.get_tok()
	for {
		s := p.stmt()
		t = p.make_node(nd_sequence, t, s)
		if p.token.tok == tk_eoi {
			break
		}
	}
	return t
}

fn (p &Parser) prt_ast(t int, mut out []string) {
	if t < 0 {
		out << ';'
		return
	}
	n := p.nodes[t]
	if n.node_type == nd_ident || n.node_type == nd_integer || n.node_type == nd_string {
		out << node_names[n.node_type] + ' '.repeat(14 - node_names[n.node_type].len) + n.value
	} else {
		out << node_names[n.node_type]
		p.prt_ast(n.left, mut out)
		p.prt_ast(n.right, mut out)
	}
}

fn main() {
	in_name := if os.args.len > 1 { os.args[1] } else { 'rsc/input.txt' }
	text := os.read_file(in_name) or {
		report_error(0, 0, "Can't open ${in_name}")
		return
	}
	mut p := Parser{}
	p.load_tokens(text)
	root := p.parse()
	mut out := []string{}
	p.prt_ast(root, mut out)
	println(out.join('\n'))
}
