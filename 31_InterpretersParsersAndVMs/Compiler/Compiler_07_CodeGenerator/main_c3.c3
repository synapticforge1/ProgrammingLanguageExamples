// Rosetta Code: Compiler/code generator - https://rosettacode.org/wiki/Compiler/code_generator
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. Reads rsc/input.txt when no file is given. See ATTRIBUTION.md.
import std::io;
import std::io::file;
import libc;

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

const int FETCH = 0;
const int STORE = 1;
const int PUSH = 2;
const int ADD = 3;
const int JMP = 18;
const int JZ = 19;
const int PRTC = 20;
const int PRTS = 21;
const int PRTI = 22;
const int HALT = 23;

const String[25] NODE_NAMES = {
	"Identifier", "String", "Integer", "Sequence", "If", "Prtc", "Prts", "Prti", "While", "Assign", "Negate", "Not",
	"Multiply", "Divide", "Mod", "Add", "Subtract", "Less", "LessEqual", "Greater", "GreaterEqual", "Equal",
	"NotEqual", "And", "Or"
};

// opcode for each node type (-1: none); binary operators are nodes 12..24, unary 10..11
const int[25] NODE_OP = { -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 16, 17, 5, 6, 7, 3, 4, 8, 10, 9, 11, 12, 13, 14, 15 };

const String[24] OP_NAMES = {
	"fetch", "store", "push", "add", "sub", "mul", "div", "mod", "lt", "gt", "le", "ge",
	"eq", "ne", "and", "or", "neg", "not", "jmp", "jz", "prtc", "prts", "prti", "halt"
};

// nodes live in one array; a child is an index, -1 means null
struct Tree
{
	int node_type;
	int left;
	int right;
	String value;
}

const int MAX_ITEMS = 4096;
Tree[MAX_ITEMS] nodes;
int nnodes;
char[MAX_ITEMS] code;
int ncode;
String[MAX_ITEMS] string_pool;
int nstrings;
String[MAX_ITEMS] globals;
int nglobals;
String text;
usz text_pos;

fn void fail(String msg)
{
	io::printn(msg);
	libc::exit(1);
}

fn int make_node(int node_type, int left, int right, String value)
{
	nodes[nnodes] = { node_type, left, right, value };
	nnodes++;
	return nnodes - 1;
}

fn void emit_byte(int x)
{
	code[ncode] = (char)x;
	ncode++;
}

fn void emit_word(int x)
{
	for (int i = 0; i < 4; i++) emit_byte((x >> (8 * i)) & 0xff);
}

fn void emit_word_at(int at, int n)
{
	for (int i = 0; i < 4; i++) code[at + i] = (char)((n >> (8 * i)) & 0xff);
}

fn int bytes_to_int(int at)
{
	uint v = 0;
	for (int i = 0; i < 4; i++) v |= (uint)code[at + i] << (uint)(8 * i);
	return (int)v;
}

fn int hole()
{
	int t = ncode;
	emit_word(0);
	return t;
}

fn int fetch_var_offset(String name)
{
	for (int i = 0; i < nglobals; i++)
	{
		if (globals[i] == name) return i;
	}
	globals[nglobals] = name;
	nglobals++;
	return nglobals - 1;
}

fn int fetch_string_offset(String s)
{
	for (int i = 0; i < nstrings; i++)
	{
		if (string_pool[i] == s) return i;
	}
	string_pool[nstrings] = s;
	nstrings++;
	return nstrings - 1;
}

fn int to_int(String s)
{
	int sign = 1;
	int v = 0;
	foreach (c : s)
	{
		if (c == '-')
		{
			sign = -1;
		}
		else
		{
			v = v * 10 + (c - '0');
		}
	}
	return v * sign;
}

fn void code_gen(int xi)
{
	if (xi < 0) return;
	Tree x = nodes[xi];
	switch (x.node_type)
	{
		case ND_IDENT:
			emit_byte(FETCH);
			emit_word(fetch_var_offset(x.value));
		case ND_INTEGER:
			emit_byte(PUSH);
			emit_word(to_int(x.value));
		case ND_STRING:
			emit_byte(PUSH);
			emit_word(fetch_string_offset(x.value));
		case ND_ASSIGN:
			int n = fetch_var_offset(nodes[x.left].value);
			code_gen(x.right);
			emit_byte(STORE);
			emit_word(n);
		case ND_IF:
			code_gen(x.left);                  // expr
			emit_byte(JZ);                     // if false, jump
			int p1 = hole();                   // make room for jump dest
			Tree body = nodes[x.right];
			code_gen(body.left);               // if true statements
			int p2 = 0;
			if (body.right >= 0)
			{
				emit_byte(JMP);                // jump over else statements
				p2 = hole();
			}
			emit_word_at(p1, ncode - p1);
			if (body.right >= 0)
			{
				code_gen(body.right);          // else statements
				emit_word_at(p2, ncode - p2);
			}
		case ND_WHILE:
			int p1 = ncode;
			code_gen(x.left);
			emit_byte(JZ);
			int p2 = hole();
			code_gen(x.right);
			emit_byte(JMP);                    // jump back to the top
			emit_word(p1 - ncode);
			emit_word_at(p2, ncode - p2);
		case ND_SEQUENCE:
			code_gen(x.left);
			code_gen(x.right);
		case ND_PRTC:
			code_gen(x.left);
			emit_byte(PRTC);
		case ND_PRTI:
			code_gen(x.left);
			emit_byte(PRTI);
		case ND_PRTS:
			code_gen(x.left);
			emit_byte(PRTS);
		default:
			if (x.node_type >= ND_NEGATE && x.node_type <= ND_NOT)
			{
				code_gen(x.left);
				emit_byte(NODE_OP[x.node_type]);
			}
			else if (x.node_type > ND_NOT)
			{
				code_gen(x.left);
				code_gen(x.right);
				emit_byte(NODE_OP[x.node_type]);
			}
			else
			{
				fail(string::tformat("error in code generator - found %d, expecting operator", x.node_type));
			}
	}
}

fn void put_addr(int pc)
{
	String s = string::tformat("%d", pc);
	for (usz i = s.len; i < 4; i++) io::print(" ");
	io::print(s);
	io::print(" ");
}

fn void list_code()
{
	io::printfn("Datasize: %d Strings: %d", nglobals, nstrings);
	for (int i = 0; i < nstrings; i++) io::printn(string_pool[i]);
	int pc = 0;
	while (pc < ncode)
	{
		put_addr(pc);
		int op = code[pc];
		pc++;
		if (op == FETCH || op == STORE)
		{
			io::printfn("%s [%d]", OP_NAMES[op], bytes_to_int(pc));
			pc += 4;
		}
		else if (op == PUSH)
		{
			io::printfn("push  %d", bytes_to_int(pc));
			pc += 4;
		}
		else if (op == JMP)
		{
			io::printfn("jmp    (%d) %d", bytes_to_int(pc), pc + bytes_to_int(pc));
			pc += 4;
		}
		else if (op == JZ)
		{
			io::printfn("jz     (%d) %d", bytes_to_int(pc), pc + bytes_to_int(pc));
			pc += 4;
		}
		else if (op >= ADD && op <= HALT)
		{
			io::printn(OP_NAMES[op]);
		}
		else
		{
			fail(string::tformat("list_code: Unknown opcode %d", op));
		}
	}
}

fn bool is_ws(char c)
{
	return c == ' ' || c == '\t' || c == '\r';
}

fn int load_ast()
{
	String line = "";
	if (text_pos < text.len)
	{
		usz e = text_pos;
		while (e < text.len && text[e] != '\n') e++;
		line = text[text_pos:e - text_pos];
		text_pos = e + 1;
	}
	line = line.trim();
	usz sp = 0;
	while (sp < line.len && !is_ws(line[sp])) sp++;
	String name = line[0:sp];
	if (name == ";") return -1;
	int node_type = -1;
	for (int t = 0; t < 25; t++)
	{
		if (NODE_NAMES[t] == name) node_type = t;
	}
	if (node_type < 0) fail(string::tformat("Unknown token %s", name));
	if (sp < line.len)
	{
		while (sp < line.len && is_ws(line[sp])) sp++;
		return make_node(node_type, -1, -1, line[sp..]);
	}
	int left = load_ast();
	int right = load_ast();
	return make_node(node_type, left, right, "");
}

fn int main(String[] args)
{
	String in_name = args.len > 1 ? args[1] : "rsc/input.txt";
	char[]? data = file::load_temp(in_name);
	if (catch data)
	{
		fail("Can't open input");
		return 1;
	}
	text = (String)data;
	text_pos = 0;
	int root = load_ast();
	code_gen(root);
	emit_byte(HALT);
	list_code();
	return 0;
}
