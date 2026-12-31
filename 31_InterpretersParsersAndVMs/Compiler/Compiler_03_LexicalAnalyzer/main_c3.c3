// Rosetta Code: Compiler/Lexical analyzer - https://rosettacode.org/wiki/Compiler/lexical_analyzer
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module lexer;

import std::io;
import std::io::file;
import libc;

const String[] ALL_SYMS = {
	"End_of_input", "Op_multiply", "Op_divide", "Op_mod", "Op_add", "Op_subtract",
	"Op_negate", "Op_not", "Op_less", "Op_lessequal", "Op_greater", "Op_greaterequal",
	"Op_equal", "Op_notequal", "Op_assign", "Op_and", "Op_or", "Keyword_if",
	"Keyword_else", "Keyword_while", "Keyword_print", "Keyword_putc", "LeftParen",
	"RightParen", "LeftBrace", "RightBrace", "Semicolon", "Comma", "Identifier",
	"Integer", "String"
};

const int TK_EOI = 0;
const int TK_MUL = 1;
const int TK_DIV = 2;
const int TK_MOD = 3;
const int TK_ADD = 4;
const int TK_SUB = 5;
const int TK_NOT = 7;
const int TK_LSS = 8;
const int TK_LEQ = 9;
const int TK_GTR = 10;
const int TK_GEQ = 11;
const int TK_EQ = 12;
const int TK_NEQ = 13;
const int TK_ASSIGN = 14;
const int TK_AND = 15;
const int TK_OR = 16;
const int TK_IF = 17;
const int TK_ELSE = 18;
const int TK_WHILE = 19;
const int TK_PRINT = 20;
const int TK_PUTC = 21;
const int TK_LPAREN = 22;
const int TK_RPAREN = 23;
const int TK_LBRACE = 24;
const int TK_RBRACE = 25;
const int TK_SEMI = 26;
const int TK_COMMA = 27;
const int TK_IDENT = 28;
const int TK_INTEGER = 29;
const int TK_STRING = 30;

struct Tok
{
	int tok;
	int line;
	int col;
	int n;
	String text; // a slice of the source
}

char[] src;
int pos = 0;
int the_ch = 32; // dummy first char - but it must be a space; -1 means end of input
int the_col = 0;
int the_line = 1;

// show error and exit
fn void fail(int line, int col, String msg) @noreturn
{
	io::printfn("%d %d %s", line, col, msg);
	libc::exit(1);
}

// get the next character from the input
fn int next_ch()
{
	if (pos < src.len)
	{
		the_ch = (int)src[pos];
		pos++;
	}
	else
	{
		the_ch = -1;
	}
	the_col++;
	if (the_ch == 10)
	{
		the_line++;
		the_col = 0;
	}
	return the_ch;
}

fn bool is_digit(int c) => c >= 48 && c <= 57;
fn bool is_alnum(int c) => is_digit(c) || (c >= 65 && c <= 90) || (c >= 97 && c <= 122);
fn bool is_space(int c) => c == 32 || (c >= 9 && c <= 13);

fn int keyword(String text)
{
	if (text == "if") return TK_IF;
	if (text == "else") return TK_ELSE;
	if (text == "print") return TK_PRINT;
	if (text == "putc") return TK_PUTC;
	if (text == "while") return TK_WHILE;
	return -1;
}

fn int symbol(int c)
{
	switch (c)
	{
		case '{': return TK_LBRACE;
		case '}': return TK_RBRACE;
		case '(': return TK_LPAREN;
		case ')': return TK_RPAREN;
		case '+': return TK_ADD;
		case '-': return TK_SUB;
		case '*': return TK_MUL;
		case '%': return TK_MOD;
		case ';': return TK_SEMI;
		case ',': return TK_COMMA;
		default: return -1;
	}
}

fn Tok make(int tok, int line, int col)
{
	return { .tok = tok, .line = line, .col = col, .n = 0, .text = "" };
}

// 'x' - character constants
fn Tok char_lit(int err_line, int err_col)
{
	next_ch(); // skip opening quote
	int n = the_ch;
	if (the_ch == '\'')
	{
		fail(err_line, err_col, "empty character constant");
	}
	else if (the_ch == '\\')
	{
		next_ch();
		if (the_ch == 'n')
		{
			n = 10;
		}
		else if (the_ch == '\\')
		{
			n = 92;
		}
		else
		{
			fail(err_line, err_col, "unknown escape sequence");
		}
	}
	if (next_ch() != '\'')
	{
		fail(err_line, err_col, "multi-character constant");
	}
	next_ch();
	Tok t = make(TK_INTEGER, err_line, err_col);
	t.n = n;
	return t;
}

// "string" (the text keeps its escapes, as the task output shows them)
fn Tok string_lit(int start, int err_line, int err_col)
{
	int first = pos; // index after the opening quote
	while (next_ch() != start)
	{
		if (the_ch == -1) fail(err_line, err_col, "EOF while scanning string literal");
		if (the_ch == 10) fail(err_line, err_col, "EOL while scanning string literal");
		if (the_ch == '\\')
		{
			next_ch();
			if (the_ch != 'n' && the_ch != '\\') fail(err_line, err_col, "escape sequence unknown");
		}
	}
	Tok t = make(TK_STRING, err_line, err_col);
	t.text = (String)src[first:pos - 1 - first];
	next_ch();
	return t;
}

// handle identifiers and integers
fn Tok ident_or_int(int err_line, int err_col)
{
	bool is_number = true;
	int first = pos - 1;
	while (is_alnum(the_ch) || the_ch == '_')
	{
		if (!is_digit(the_ch)) is_number = false;
		next_ch();
	}
	int last = the_ch == -1 ? pos : pos - 1; // index after the last character read
	if (last == first)
	{
		fail(err_line, err_col, "ident_or_int: unrecognized character");
	}
	String text = (String)src[first:last - first];
	if (is_digit((int)text[0]))
	{
		if (!is_number) fail(err_line, err_col, "invalid number");
		Tok t = make(TK_INTEGER, err_line, err_col);
		t.n = text.to_int()!!;
		return t;
	}
	int k = keyword(text);
	if (k >= 0) return make(k, err_line, err_col);
	Tok t = make(TK_IDENT, err_line, err_col);
	t.text = text;
	return t;
}

// look ahead for '>=', etc.
fn Tok follow(int expect, int ifyes, int ifno, int err_line, int err_col)
{
	if (next_ch() == expect)
	{
		next_ch();
		return make(ifyes, err_line, err_col);
	}
	if (ifno == TK_EOI)
	{
		fail(err_line, err_col, "follow: unrecognized character");
	}
	return make(ifno, err_line, err_col);
}

// return the next token
fn Tok gettok()
{
	while (true)
	{
		while (is_space(the_ch)) next_ch();
		int err_line = the_line;
		int err_col = the_col;
		if (the_ch == -1) return make(TK_EOI, err_line, err_col);
		if (the_ch == '/')
		{
			if (next_ch() != '*') return make(TK_DIV, err_line, err_col);
			// comment found
			next_ch();
			bool closed = false;
			while (!closed)
			{
				if (the_ch == '*')
				{
					if (next_ch() == '/')
					{
						next_ch();
						closed = true;
					}
				}
				else if (the_ch == -1)
				{
					fail(err_line, err_col, "EOF in comment");
				}
				else
				{
					next_ch();
				}
			}
			continue;
		}
		if (the_ch == '\'') return char_lit(err_line, err_col);
		if (the_ch == '<') return follow('=', TK_LEQ, TK_LSS, err_line, err_col);
		if (the_ch == '>') return follow('=', TK_GEQ, TK_GTR, err_line, err_col);
		if (the_ch == '=') return follow('=', TK_EQ, TK_ASSIGN, err_line, err_col);
		if (the_ch == '!') return follow('=', TK_NEQ, TK_NOT, err_line, err_col);
		if (the_ch == '&') return follow('&', TK_AND, TK_EOI, err_line, err_col);
		if (the_ch == '|') return follow('|', TK_OR, TK_EOI, err_line, err_col);
		if (the_ch == '"') return string_lit(the_ch, err_line, err_col);
		int sym = symbol(the_ch);
		if (sym >= 0)
		{
			next_ch();
			return make(sym, err_line, err_col);
		}
		return ident_or_int(err_line, err_col);
	}
}

fn int main(String[] args)
{
	String name = args.len > 1 ? args[1] : "rsc/input.txt";
	src = file::load_temp(name)!!;
	while (true)
	{
		Tok t = gettok();
		io::printf("%5d  %5d %-14s", t.line, t.col, ALL_SYMS[t.tok]);
		if (t.tok == TK_INTEGER)
		{
			io::printf(" %d", t.n);
		}
		else if (t.tok == TK_IDENT)
		{
			io::printf(" %s", t.text);
		}
		else if (t.tok == TK_STRING)
		{
			io::printf(" \"%s\"", t.text);
		}
		io::printn("");
		if (t.tok == TK_EOI) break;
	}
	return 0;
}
