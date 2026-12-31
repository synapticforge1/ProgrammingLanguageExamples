// Rosetta Code: Compiler/Verifying syntax - https://rosettacode.org/wiki/Compiler/Verifying_syntax
// Transliterated from main_c.c (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads the statements from the first argument when given, otherwise rsc/input.txt; an exception replaces C's longjmp.
import std.array : replicate, split;
import std.ascii : isAlpha, isAlphaNum, isDigit, isWhite;
import std.file : readText;
import std.stdio : stdout;
import std.algorithm.searching : startsWith;

class Failed : Exception
{
    this() { super("failed"); }
}

string src; // the statement being checked
size_t pos; // current position in it

char ch(size_t i) { return i < src.length ? src[i] : '\0'; }

bool at(char c)
{
    if (ch(pos) == c) { pos++; return true; }
    return false;
}

bool test(string s)
{
    return src[pos .. $].startsWith(s) && !isAlphaNum(ch(pos + s.length)) && ch(pos + s.length) != '_';
}

bool isWord(string s)
{
    if (test(s)) { pos += s.length; return true; }
    return false;
}

void error(string message)
{
    stdout.write("false  ", src, "\n", " ".replicate(pos + 7), "^ ", message, "\n");
    throw new Failed();
}

void skipSpace() { while (isWhite(ch(pos))) pos++; }

void expr(int level)
{
    skipSpace();
    if (at('('))
    {
        expr(0);
        if (!at(')')) error("missing close paren");
    }
    else if (level <= 4 && isWord("not"))
    {
        expr(6);
    }
    else if (test("or") || test("and") || test("not"))
    {
        error("expected a primary, found an operator");
    }
    else if (isDigit(ch(pos)))
    {
        while (isDigit(ch(pos))) pos++;
    }
    else if (isAlpha(ch(pos)))
    {
        while (isAlphaNum(ch(pos)) || ch(pos) == '_') pos++;
    }
    else
    {
        error("expected a primary");
    }

    while (true) // then look for zero or more valid following operators
    {
        skipSpace();
        if (level <= 2 && isWord("or")) expr(3);
        else if (level <= 3 && isWord("and")) expr(4);
        else if (level <= 4 && (at('=') || at('<'))) expr(5);
        else if (level == 5 && (ch(pos) == '=' || ch(pos) == '<')) error("non-associative");
        else if (level <= 6 && (at('+') || at('-'))) expr(7);
        else if (level <= 7 && (at('*') || at('/'))) expr(8);
        else break;
    }
}

void parse(string source)
{
    src = source;
    pos = 0;
    try
    {
        expr(0);
        if (pos < src.length) error("unexpected character following valid parse");
        stdout.write(" true  ", src, "\n");
    }
    catch (Failed)
    {
    }
}

void main(string[] args)
{
    string path = args.length > 1 ? args[1] : "rsc/input.txt";
    foreach (raw; readText(path).split('\n'))
    {
        string line = (raw.length > 0 && raw[$ - 1] == '\r') ? raw[0 .. $ - 1] : raw;
        if (line.length > 0) parse(line);
    }
}
