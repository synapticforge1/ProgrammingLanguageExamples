// Rosetta Code: Compiler/Verifying syntax - https://rosettacode.org/wiki/Compiler/Verifying_syntax
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads the statements from the first argument when given, otherwise rsc/input.txt; bool results replace C's longjmp.
import std::io;
import std::io::file;

String src;  // the statement being checked
int pos;     // current position in it

fn char ch(int i)
{
	return i < (int)src.len ? src[i] : 0;
}

fn bool is_space(char c) => c == ' ' || (c >= 9 && c <= 13);
fn bool is_digit(char c) => c >= '0' && c <= '9';
fn bool is_alpha(char c) => (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z');
fn bool is_alnum(char c) => is_digit(c) || is_alpha(c);

fn bool at(char c)
{
	if (ch(pos) == c) { pos++; return true; }
	return false;
}

fn bool test(String s)
{
	int n = (int)s.len;
	if (pos + n > (int)src.len) return false;
	if (src[pos:n] != s) return false;
	return !is_alnum(ch(pos + n)) && ch(pos + n) != '_';
}

fn bool is_word(String s)
{
	if (test(s)) { pos += (int)s.len; return true; }
	return false;
}

// fail prints the error report and returns false so the callers can stop.
fn bool fail(String message)
{
	io::printf("false  %s\n", src);
	for (int i = 0; i < pos + 7; i++) io::print(" ");
	io::printf("^ %s\n", message);
	return false;
}

fn void skip_space()
{
	while (is_space(ch(pos))) pos++;
}

fn bool expr(int level)
{
	skip_space();
	if (at('('))
	{
		if (!expr(0)) return false;
		if (!at(')')) return fail("missing close paren");
	}
	else if (level <= 4 && is_word("not"))
	{
		if (!expr(6)) return false;
	}
	else if (test("or") || test("and") || test("not"))
	{
		return fail("expected a primary, found an operator");
	}
	else if (is_digit(ch(pos)))
	{
		while (is_digit(ch(pos))) pos++;
	}
	else if (is_alpha(ch(pos)))
	{
		while (is_alnum(ch(pos)) || ch(pos) == '_') pos++;
	}
	else
	{
		return fail("expected a primary");
	}

	while (true) // then look for zero or more valid following operators
	{
		skip_space();
		if (level <= 2 && is_word("or"))
		{
			if (!expr(3)) return false;
		}
		else if (level <= 3 && is_word("and"))
		{
			if (!expr(4)) return false;
		}
		else if (level <= 4 && (at('=') || at('<')))
		{
			if (!expr(5)) return false;
		}
		else if (level == 5 && (ch(pos) == '=' || ch(pos) == '<'))
		{
			return fail("non-associative");
		}
		else if (level <= 6 && (at('+') || at('-')))
		{
			if (!expr(7)) return false;
		}
		else if (level <= 7 && (at('*') || at('/')))
		{
			if (!expr(8)) return false;
		}
		else
		{
			break;
		}
	}
	return true;
}

fn void parse(String source)
{
	src = source;
	pos = 0;
	if (!expr(0)) return;
	if (pos < (int)src.len)
	{
		fail("unexpected character following valid parse");
		return;
	}
	io::printf(" true  %s\n", src);
}

fn void main(String[] args)
{
	String path = args.len > 1 ? args[1] : "rsc/input.txt";
	char[] data = file::load_temp(path)!!;
	String text = (String)data;
	foreach (raw : text.tsplit("\n"))
	{
		String line = raw;
		if (line.len > 0 && line[line.len - 1] == '\r') line = line[:line.len - 1];
		if (line.len > 0) parse(line);
	}
}
