// Rosetta Code: Compiler/Lexical analyzer - https://rosettacode.org/wiki/Compiler/lexical_analyzer
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import os

const all_syms = ['End_of_input', 'Op_multiply', 'Op_divide', 'Op_mod', 'Op_add', 'Op_subtract',
	'Op_negate', 'Op_not', 'Op_less', 'Op_lessequal', 'Op_greater', 'Op_greaterequal', 'Op_equal',
	'Op_notequal', 'Op_assign', 'Op_and', 'Op_or', 'Keyword_if', 'Keyword_else', 'Keyword_while',
	'Keyword_print', 'Keyword_putc', 'LeftParen', 'RightParen', 'LeftBrace', 'RightBrace',
	'Semicolon', 'Comma', 'Identifier', 'Integer', 'String']

const tk_eoi = 0
const tk_mul = 1
const tk_div = 2
const tk_mod = 3
const tk_add = 4
const tk_sub = 5
const tk_not = 7
const tk_lss = 8
const tk_leq = 9
const tk_gtr = 10
const tk_geq = 11
const tk_eq = 12
const tk_neq = 13
const tk_assign = 14
const tk_and = 15
const tk_or = 16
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

struct Tok {
mut:
	tok  int
	line int
	col  int
	n    int
	text string
}

struct Lexer {
mut:
	src  []u8
	pos  int
	ch   int = 32 // dummy first char - but it must be a space; -1 means end of input
	col  int
	line int = 1
}

fn c(r rune) int {
	return int(r)
}

// show error and exit
@[noreturn]
fn fail(line int, col int, msg string) {
	println('${line} ${col} ${msg}')
	exit(1)
}

// get the next character from the input
fn (mut l Lexer) next_ch() int {
	if l.pos < l.src.len {
		l.ch = int(l.src[l.pos])
		l.pos++
	} else {
		l.ch = -1
	}
	l.col++
	if l.ch == 10 {
		l.line++
		l.col = 0
	}
	return l.ch
}

fn is_digit(ch int) bool {
	return ch >= 48 && ch <= 57
}

fn is_alnum(ch int) bool {
	return is_digit(ch) || (ch >= 65 && ch <= 90) || (ch >= 97 && ch <= 122)
}

fn is_space(ch int) bool {
	return ch == 32 || (ch >= 9 && ch <= 13)
}

fn keyword(text string) int {
	return match text {
		'if' { tk_if }
		'else' { tk_else }
		'print' { tk_print }
		'putc' { tk_putc }
		'while' { tk_while }
		else { -1 }
	}
}

fn symbol(ch int) int {
	return match ch {
		c(`{`) { tk_lbrace }
		c(`}`) { tk_rbrace }
		c(`(`) { tk_lparen }
		c(`)`) { tk_rparen }
		c(`+`) { tk_add }
		c(`-`) { tk_sub }
		c(`*`) { tk_mul }
		c(`%`) { tk_mod }
		c(`;`) { tk_semi }
		c(`,`) { tk_comma }
		else { -1 }
	}
}

// 'x' - character constants
fn (mut l Lexer) char_lit(err_line int, err_col int) Tok {
	l.next_ch() // skip opening quote
	mut n := l.ch
	if l.ch == c(`'`) {
		fail(err_line, err_col, 'empty character constant')
	} else if l.ch == c(`\\`) {
		l.next_ch()
		if l.ch == c(`n`) {
			n = 10
		} else if l.ch == c(`\\`) {
			n = 92
		} else {
			fail(err_line, err_col, 'unknown escape sequence \\${l.ch}')
		}
	}
	if l.next_ch() != c(`'`) {
		fail(err_line, err_col, 'multi-character constant')
	}
	l.next_ch()
	return Tok{
		tok:  tk_integer
		line: err_line
		col:  err_col
		n:    n
	}
}

// "string" (the text keeps its escapes, as the task output shows them)
fn (mut l Lexer) string_lit(start int, err_line int, err_col int) Tok {
	mut text := []u8{}
	for l.next_ch() != start {
		if l.ch == -1 {
			fail(err_line, err_col, 'EOF while scanning string literal')
		}
		if l.ch == 10 {
			fail(err_line, err_col, 'EOL while scanning string literal')
		}
		if l.ch == c(`\\`) {
			l.next_ch()
			if l.ch != c(`n`) && l.ch != c(`\\`) {
				fail(err_line, err_col, 'escape sequence unknown \\${l.ch}')
			}
			text << u8(92)
		}
		text << u8(l.ch)
	}
	l.next_ch()
	return Tok{
		tok:  tk_string
		line: err_line
		col:  err_col
		text: text.bytestr()
	}
}

// handle identifiers and integers
fn (mut l Lexer) ident_or_int(err_line int, err_col int) Tok {
	mut is_number := true
	mut text := []u8{}
	for is_alnum(l.ch) || l.ch == c(`_`) {
		text << u8(l.ch)
		if !is_digit(l.ch) {
			is_number = false
		}
		l.next_ch()
	}
	if text.len == 0 {
		fail(err_line, err_col, 'ident_or_int: unrecognized character: (${l.ch})')
	}
	s := text.bytestr()
	if is_digit(int(text[0])) {
		if !is_number {
			fail(err_line, err_col, 'invalid number: ${s}')
		}
		return Tok{
			tok:  tk_integer
			line: err_line
			col:  err_col
			n:    s.int()
		}
	}
	k := keyword(s)
	if k >= 0 {
		return Tok{
			tok:  k
			line: err_line
			col:  err_col
		}
	}
	return Tok{
		tok:  tk_ident
		line: err_line
		col:  err_col
		text: s
	}
}

// look ahead for '>=', etc.
fn (mut l Lexer) follow(expect int, ifyes int, ifno int, err_line int, err_col int) Tok {
	if l.next_ch() == expect {
		l.next_ch()
		return Tok{
			tok:  ifyes
			line: err_line
			col:  err_col
		}
	}
	if ifno == tk_eoi {
		fail(err_line, err_col, 'follow: unrecognized character: (${l.ch})')
	}
	return Tok{
		tok:  ifno
		line: err_line
		col:  err_col
	}
}

// return the next token
fn (mut l Lexer) gettok() Tok {
	for {
		for is_space(l.ch) {
			l.next_ch()
		}
		err_line := l.line
		err_col := l.col
		if l.ch == -1 {
			return Tok{
				tok:  tk_eoi
				line: err_line
				col:  err_col
			}
		}
		if l.ch == c(`/`) {
			if l.next_ch() != c(`*`) {
				return Tok{
					tok:  tk_div
					line: err_line
					col:  err_col
				}
			}
			// comment found
			l.next_ch()
			mut closed := false
			for !closed {
				if l.ch == c(`*`) {
					if l.next_ch() == c(`/`) {
						l.next_ch()
						closed = true
					}
				} else if l.ch == -1 {
					fail(err_line, err_col, 'EOF in comment')
				} else {
					l.next_ch()
				}
			}
			continue
		}
		if l.ch == c(`'`) {
			return l.char_lit(err_line, err_col)
		}
		if l.ch == c(`<`) {
			return l.follow(c(`=`), tk_leq, tk_lss, err_line, err_col)
		}
		if l.ch == c(`>`) {
			return l.follow(c(`=`), tk_geq, tk_gtr, err_line, err_col)
		}
		if l.ch == c(`=`) {
			return l.follow(c(`=`), tk_eq, tk_assign, err_line, err_col)
		}
		if l.ch == c(`!`) {
			return l.follow(c(`=`), tk_neq, tk_not, err_line, err_col)
		}
		if l.ch == c(`&`) {
			return l.follow(c(`&`), tk_and, tk_eoi, err_line, err_col)
		}
		if l.ch == c(`|`) {
			return l.follow(c(`|`), tk_or, tk_eoi, err_line, err_col)
		}
		if l.ch == c(`"`) {
			return l.string_lit(l.ch, err_line, err_col)
		}
		sym := symbol(l.ch)
		if sym >= 0 {
			l.next_ch()
			return Tok{
				tok:  sym
				line: err_line
				col:  err_col
			}
		}
		return l.ident_or_int(err_line, err_col)
	}
	return Tok{}
}

fn main() {
	name := if os.args.len > 1 { os.args[1] } else { 'rsc/input.txt' }
	mut l := Lexer{
		src: os.read_bytes(name) or { panic(err) }
	}
	for {
		t := l.gettok()
		mut out := '${t.line:5d}  ${t.col:5d} ${all_syms[t.tok]:-14s}'
		if t.tok == tk_integer {
			out += ' ${t.n}'
		} else if t.tok == tk_ident {
			out += ' ${t.text}'
		} else if t.tok == tk_string {
			out += ' "${t.text}"'
		}
		println(out)
		if t.tok == tk_eoi {
			break
		}
	}
}
