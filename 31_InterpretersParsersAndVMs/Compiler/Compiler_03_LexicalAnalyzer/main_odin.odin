// Rosetta Code: Compiler/Lexical analyzer - https://rosettacode.org/wiki/Compiler/lexical_analyzer
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"
import "core:strconv"

ALL_SYMS :: [31]string{
	"End_of_input", "Op_multiply", "Op_divide", "Op_mod", "Op_add", "Op_subtract",
	"Op_negate", "Op_not", "Op_less", "Op_lessequal", "Op_greater", "Op_greaterequal",
	"Op_equal", "Op_notequal", "Op_assign", "Op_and", "Op_or", "Keyword_if",
	"Keyword_else", "Keyword_while", "Keyword_print", "Keyword_putc", "LeftParen",
	"RightParen", "LeftBrace", "RightBrace", "Semicolon", "Comma", "Identifier",
	"Integer", "String",
}

TK_EOI :: 0
TK_MUL :: 1
TK_DIV :: 2
TK_MOD :: 3
TK_ADD :: 4
TK_SUB :: 5
TK_NOT :: 7
TK_LSS :: 8
TK_LEQ :: 9
TK_GTR :: 10
TK_GEQ :: 11
TK_EQ :: 12
TK_NEQ :: 13
TK_ASSIGN :: 14
TK_AND :: 15
TK_OR :: 16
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

Tok :: struct {
	tok:  int,
	line: int,
	col:  int,
	n:    int,
	text: string, // a slice of the source
}

src: string
pos := 0
the_ch := 32 // dummy first char - but it must be a space; -1 means end of input
the_col := 0
the_line := 1

// show error and exit
fail :: proc(line, col: int, msg: string) {
	fmt.printfln("%d %d %s", line, col, msg)
	os.exit(1)
}

// get the next character from the input
next_ch :: proc() -> int {
	if pos < len(src) {
		the_ch = int(src[pos])
		pos += 1
	} else {
		the_ch = -1
	}
	the_col += 1
	if the_ch == 10 {
		the_line += 1
		the_col = 0
	}
	return the_ch
}

is_digit :: proc(c: int) -> bool {return c >= 48 && c <= 57}
is_alnum :: proc(c: int) -> bool {return is_digit(c) || (c >= 65 && c <= 90) || (c >= 97 && c <= 122)}
is_space :: proc(c: int) -> bool {return c == 32 || (c >= 9 && c <= 13)}

keyword :: proc(text: string) -> int {
	switch text {
	case "if":    return TK_IF
	case "else":  return TK_ELSE
	case "print": return TK_PRINT
	case "putc":  return TK_PUTC
	case "while": return TK_WHILE
	}
	return -1
}

symbol :: proc(c: int) -> int {
	switch c {
	case '{': return TK_LBRACE
	case '}': return TK_RBRACE
	case '(': return TK_LPAREN
	case ')': return TK_RPAREN
	case '+': return TK_ADD
	case '-': return TK_SUB
	case '*': return TK_MUL
	case '%': return TK_MOD
	case ';': return TK_SEMI
	case ',': return TK_COMMA
	}
	return -1
}

// 'x' - character constants
char_lit :: proc(err_line, err_col: int) -> Tok {
	next_ch() // skip opening quote
	n := the_ch
	if the_ch == '\'' {
		fail(err_line, err_col, "empty character constant")
	} else if the_ch == '\\' {
		next_ch()
		if the_ch == 'n' {
			n = 10
		} else if the_ch == '\\' {
			n = 92
		} else {
			fail(err_line, err_col, "unknown escape sequence")
		}
	}
	if next_ch() != '\'' {
		fail(err_line, err_col, "multi-character constant")
	}
	next_ch()
	return Tok{tok = TK_INTEGER, line = err_line, col = err_col, n = n}
}

// "string" (the text keeps its escapes, as the task output shows them)
string_lit :: proc(start, err_line, err_col: int) -> Tok {
	first := pos // index after the opening quote
	for next_ch() != start {
		if the_ch == -1 {fail(err_line, err_col, "EOF while scanning string literal")}
		if the_ch == 10 {fail(err_line, err_col, "EOL while scanning string literal")}
		if the_ch == '\\' {
			next_ch()
			if the_ch != 'n' && the_ch != '\\' {fail(err_line, err_col, "escape sequence unknown")}
		}
	}
	text := src[first:pos - 1]
	next_ch()
	return Tok{tok = TK_STRING, line = err_line, col = err_col, text = text}
}

// handle identifiers and integers
ident_or_int :: proc(err_line, err_col: int) -> Tok {
	is_number := true
	first := pos - 1
	for is_alnum(the_ch) || the_ch == '_' {
		if !is_digit(the_ch) {is_number = false}
		next_ch()
	}
	last := pos if the_ch == -1 else pos - 1 // index after the last character read
	if last == first {
		fail(err_line, err_col, "ident_or_int: unrecognized character")
	}
	text := src[first:last]
	if is_digit(int(text[0])) {
		if !is_number {fail(err_line, err_col, "invalid number")}
		n, _ := strconv.parse_int(text)
		return Tok{tok = TK_INTEGER, line = err_line, col = err_col, n = n}
	}
	k := keyword(text)
	if k >= 0 {return Tok{tok = k, line = err_line, col = err_col}}
	return Tok{tok = TK_IDENT, line = err_line, col = err_col, text = text}
}

// look ahead for '>=', etc.
follow :: proc(expect, ifyes, ifno, err_line, err_col: int) -> Tok {
	if next_ch() == expect {
		next_ch()
		return Tok{tok = ifyes, line = err_line, col = err_col}
	}
	if ifno == TK_EOI {
		fail(err_line, err_col, "follow: unrecognized character")
	}
	return Tok{tok = ifno, line = err_line, col = err_col}
}

// return the next token
gettok :: proc() -> Tok {
	for {
		for is_space(the_ch) {next_ch()}
		err_line := the_line
		err_col := the_col
		if the_ch == -1 {return Tok{tok = TK_EOI, line = err_line, col = err_col}}
		if the_ch == '/' {
			if next_ch() != '*' {return Tok{tok = TK_DIV, line = err_line, col = err_col}}
			// comment found
			next_ch()
			closed := false
			for !closed {
				if the_ch == '*' {
					if next_ch() == '/' {
						next_ch()
						closed = true
					}
				} else if the_ch == -1 {
					fail(err_line, err_col, "EOF in comment")
				} else {
					next_ch()
				}
			}
			continue
		}
		if the_ch == '\'' {return char_lit(err_line, err_col)}
		if the_ch == '<' {return follow('=', TK_LEQ, TK_LSS, err_line, err_col)}
		if the_ch == '>' {return follow('=', TK_GEQ, TK_GTR, err_line, err_col)}
		if the_ch == '=' {return follow('=', TK_EQ, TK_ASSIGN, err_line, err_col)}
		if the_ch == '!' {return follow('=', TK_NEQ, TK_NOT, err_line, err_col)}
		if the_ch == '&' {return follow('&', TK_AND, TK_EOI, err_line, err_col)}
		if the_ch == '|' {return follow('|', TK_OR, TK_EOI, err_line, err_col)}
		if the_ch == '"' {return string_lit(the_ch, err_line, err_col)}
		sym := symbol(the_ch)
		if sym >= 0 {
			next_ch()
			return Tok{tok = sym, line = err_line, col = err_col}
		}
		return ident_or_int(err_line, err_col)
	}
}

main :: proc() {
	name := os.args[1] if len(os.args) > 1 else "rsc/input.txt"
	data, err := os.read_entire_file_from_path(name, context.allocator)
	if err != nil {
		fmt.printfln("Can't open %s", name)
		os.exit(1)
	}
	src = string(data)
	syms := ALL_SYMS
	for {
		t := gettok()
		fmt.printf("%5d  %5d %-14s", t.line, t.col, syms[t.tok])
		if t.tok == TK_INTEGER {
			fmt.printf(" %d", t.n)
		} else if t.tok == TK_IDENT {
			fmt.printf(" %s", t.text)
		} else if t.tok == TK_STRING {
			fmt.printf(" \"%s\"", t.text)
		}
		fmt.println()
		if t.tok == TK_EOI {break}
	}
}
