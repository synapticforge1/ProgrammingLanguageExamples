// Rosetta Code: Compiler/Syntax analyzer - https://rosettacode.org/wiki/Compiler/syntax_analyzer
// Transliterated from main_go.go (Rosetta Code has no C3 solution). Task text: GFDL 1.3. Reads rsc/input.txt when no file is given. See ATTRIBUTION.md.
import std::io;
import std::io::file;
import libc;

const int TK_EOI = 0;
const int TK_SUB = 5;
const int TK_ADD = 4;
const int TK_NEGATE = 6;
const int TK_NOT = 7;
const int TK_ASSIGN = 14;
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

const int ND_IDENT = 0;
const int ND_STRING = 1;
const int ND_INTEGER = 2;
const int ND_SEQUENCE = 3;
const int ND_IF = 4;
const int ND_PRTC = 5;
const int ND_PRTS = 6;
const int ND_PRTI = 7;
const int ND_WHILE = 8;
const int ND_ASSIGN = 9;
const int ND_NEGATE = 10;
const int ND_NOT = 11;

const String[31] TOKEN_NAMES = {
	"End_of_input", "Op_multiply", "Op_divide", "Op_mod", "Op_add", "Op_subtract", "Op_negate", "Op_not", "Op_less",
	"Op_lessequal", "Op_greater", "Op_greaterequal", "Op_equal", "Op_notequal", "Op_assign", "Op_and", "Op_or",
	"Keyword_if", "Keyword_else", "Keyword_while", "Keyword_print", "Keyword_putc", "LeftParen", "RightParen",
	"LeftBrace", "RightBrace", "Semicolon", "Comma", "Identifier", "Integer", "String"
};

const String[25] NODE_NAMES = {
	"Identifier", "String", "Integer", "Sequence", "If", "Prtc", "Prts", "Prti", "While", "Assign", "Negate", "Not",
	"Multiply", "Divide", "Mod", "Add", "Subtract", "Less", "LessEqual", "Greater", "GreaterEqual", "Equal",
	"NotEqual", "And", "Or"
};

// precedence per token (-1: not an operator); binary operators are 4..13, unary ones 14
const int[31] PRECEDENCE = {
	-1, 13, 13, 13, 12, 12, 14, 14, 10, 10, 10, 10, 9, 9, -1, 5, 4,
	-1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
};
// node type made for each binary operator token
const int[17] BINARY_NODE = { -1, 12, 13, 14, 15, 16, -1, -1, 17, 18, 19, 20, 21, 22, -1, 23, 24 };

struct Token
{
	int tok;
	int err_ln;
	int err_col;
	String text;
}

// nodes live in one array; a child is an index, -1 means null
struct Tree
{
	int node_type;
	int left;
	int right;
	String value;
}

const int MAX_ITEMS = 4096;
Token[MAX_ITEMS] tokens;
int ntokens;
int pos;
Token token;
Tree[MAX_ITEMS] nodes;
int nnodes;

fn bool is_binary(int t)
{
	return PRECEDENCE[t] >= 4 && PRECEDENCE[t] <= 13;
}

fn void report_error(int line, int col, String msg)
{
	io::eprintfn("(%d, %d) error : %s", line, col, msg);
	libc::exit(1);
}

fn bool is_ws(char c)
{
	return c == ' ' || c == '\t' || c == '\r';
}

fn int to_int(String s)
{
	int v = 0;
	foreach (c : s) v = v * 10 + (c - '0');
	return v;
}

fn void load_tokens(String text)
{
	foreach (raw : text.tsplit("\n"))
	{
		String line = raw.trim();
		if (line.len == 0) continue;
		// {lineno} {colno} token optional, separated by runs of spaces
		String[3] f;
		usz i = 0;
		for (int k = 0; k < 3; k++)
		{
			while (i < line.len && is_ws(line[i])) i++;
			usz start = i;
			while (i < line.len && !is_ws(line[i])) i++;
			f[k] = line[start:i - start];
		}
		while (i < line.len && is_ws(line[i])) i++;
		int tok = -1;
		for (int t = 0; t < 31; t++)
		{
			if (TOKEN_NAMES[t] == f[2]) tok = t;
		}
		if (tok < 0) report_error(0, 0, "Unknown token");
		tokens[ntokens] = { tok, to_int(f[0]), to_int(f[1]), line[i..] };
		ntokens++;
	}
}

fn void get_tok()
{
	if (pos < ntokens)
	{
		token = tokens[pos];
		pos++;
	}
	else
	{
		token = { TK_EOI, 0, 0, "" };
	}
}

fn int make_node(int type, int left, int right)
{
	nodes[nnodes] = { type, left, right, "" };
	nnodes++;
	return nnodes - 1;
}

fn int make_leaf(int type, String value)
{
	nodes[nnodes] = { type, -1, -1, value };
	nnodes++;
	return nnodes - 1;
}

fn void expect(String msg, int s)
{
	if (token.tok == s)
	{
		get_tok();
		return;
	}
	report_error(token.err_ln, token.err_col, string::tformat("%s: Expecting '%s', found '%s'", msg, TOKEN_NAMES[s], TOKEN_NAMES[token.tok]));
}

fn int expr(int p)
{
	int x = -1;
	if (token.tok == TK_LPAREN)
	{
		x = paren_expr();
	}
	else if (token.tok == TK_SUB || token.tok == TK_ADD)
	{
		int op = token.tok;
		get_tok();
		int node = expr(PRECEDENCE[TK_NEGATE]);
		x = op == TK_SUB ? make_node(ND_NEGATE, node, -1) : node;
	}
	else if (token.tok == TK_NOT)
	{
		get_tok();
		int node = expr(PRECEDENCE[TK_NOT]);
		x = make_node(ND_NOT, node, -1);
	}
	else if (token.tok == TK_IDENT)
	{
		x = make_leaf(ND_IDENT, token.text);
		get_tok();
	}
	else if (token.tok == TK_INTEGER)
	{
		x = make_leaf(ND_INTEGER, token.text);
		get_tok();
	}
	else
	{
		report_error(token.err_ln, token.err_col, string::tformat("Expecting a primary, found: %s", TOKEN_NAMES[token.tok]));
	}
	while (is_binary(token.tok) && PRECEDENCE[token.tok] >= p)
	{
		int op = token.tok;
		get_tok();
		int node = expr(PRECEDENCE[op] + 1);
		x = make_node(BINARY_NODE[op], x, node);
	}
	return x;
}

fn int paren_expr()
{
	expect("parenExpr", TK_LPAREN);
	int t = expr(0);
	expect("parenExpr", TK_RPAREN);
	return t;
}

fn int stmt()
{
	int t = -1;
	if (token.tok == TK_IF)
	{
		get_tok();
		int e = paren_expr();
		int s = stmt();
		int s2 = -1;
		if (token.tok == TK_ELSE)
		{
			get_tok();
			s2 = stmt();
		}
		int inner = make_node(ND_IF, s, s2);
		t = make_node(ND_IF, e, inner);
	}
	else if (token.tok == TK_PUTC)
	{
		get_tok();
		int e = paren_expr();
		t = make_node(ND_PRTC, e, -1);
		expect("Putc", TK_SEMI);
	}
	else if (token.tok == TK_PRINT)
	{
		get_tok();
		expect("Print", TK_LPAREN);
		while (true)
		{
			int e;
			if (token.tok == TK_STRING)
			{
				int leaf = make_leaf(ND_STRING, token.text);
				e = make_node(ND_PRTS, leaf, -1);
				get_tok();
			}
			else
			{
				int x = expr(0);
				e = make_node(ND_PRTI, x, -1);
			}
			t = make_node(ND_SEQUENCE, t, e);
			if (token.tok != TK_COMMA) break;
			get_tok();
		}
		expect("Print", TK_RPAREN);
		expect("Print", TK_SEMI);
	}
	else if (token.tok == TK_SEMI)
	{
		get_tok();
	}
	else if (token.tok == TK_IDENT)
	{
		int v = make_leaf(ND_IDENT, token.text);
		get_tok();
		expect("assign", TK_ASSIGN);
		int e = expr(0);
		t = make_node(ND_ASSIGN, v, e);
		expect("assign", TK_SEMI);
	}
	else if (token.tok == TK_WHILE)
	{
		get_tok();
		int e = paren_expr();
		int s = stmt();
		t = make_node(ND_WHILE, e, s);
	}
	else if (token.tok == TK_LBRACE)
	{
		get_tok();
		while (token.tok != TK_RBRACE && token.tok != TK_EOI)
		{
			int s = stmt();
			t = make_node(ND_SEQUENCE, t, s);
		}
		expect("Lbrace", TK_RBRACE);
	}
	else if (token.tok == TK_EOI)
	{
	}
	else
	{
		report_error(token.err_ln, token.err_col, string::tformat("expecting start of statement, found '%s'", TOKEN_NAMES[token.tok]));
	}
	return t;
}

fn int parse()
{
	int t = -1;
	get_tok();
	do
	{
		int s = stmt();
		t = make_node(ND_SEQUENCE, t, s);
	}
	while (token.tok != TK_EOI);
	return t;
}

fn void prt_ast(int t)
{
	if (t < 0)
	{
		io::printn(";");
		return;
	}
	Tree n = nodes[t];
	String name = NODE_NAMES[n.node_type];
	if (n.node_type == ND_IDENT || n.node_type == ND_INTEGER || n.node_type == ND_STRING)
	{
		io::print(name);
		for (usz i = name.len; i < 14; i++) io::print(" ");
		io::printn(n.value);
	}
	else
	{
		io::printn(name);
		prt_ast(n.left);
		prt_ast(n.right);
	}
}

fn int main(String[] args)
{
	String in_name = args.len > 1 ? args[1] : "rsc/input.txt";
	char[]? data = file::load_temp(in_name);
	if (catch data)
	{
		report_error(0, 0, "Can't open input");
		return 1;
	}
	load_tokens((String)data);
	prt_ast(parse());
	return 0;
}
