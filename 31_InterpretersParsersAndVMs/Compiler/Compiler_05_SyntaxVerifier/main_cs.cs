// Rosetta Code: Compiler/Verifying syntax - https://rosettacode.org/wiki/Compiler/Verifying_syntax
// Transliterated from main_c.c (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads the statements from the first argument when given, otherwise rsc/input.txt; an exception replaces C's longjmp.
using System;
using System.IO;
using System.Text;

var path = args.Length > 0 ? args[0] : "rsc/input.txt";
var stdout = new StreamWriter(Console.OpenStandardOutput(), new UTF8Encoding(false)) { NewLine = "\n" };

string src = "";  // the statement being checked
int pos = 0;       // current position in it

char Ch(int i) => i < src.Length ? src[i] : '\0';
bool IsSpace(char c) => c == ' ' || (c >= '\t' && c <= '\r');
bool IsDigit(char c) => c >= '0' && c <= '9';
bool IsAlpha(char c) => (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z');
bool IsAlnum(char c) => IsDigit(c) || IsAlpha(c);

bool At(char c)
{
    if (Ch(pos) == c) { pos++; return true; }
    return false;
}

bool Test(string s) =>
    string.CompareOrdinal(src, pos, s, 0, s.Length) == 0 && pos + s.Length <= src.Length &&
    !IsAlnum(Ch(pos + s.Length)) && Ch(pos + s.Length) != '_';

bool Is(string s)
{
    if (Test(s)) { pos += s.Length; return true; }
    return false;
}

void Error(string message)
{
    stdout.Write("false  " + src + "\n" + new string(' ', pos + 7) + "^ " + message + "\n");
    throw new Failed();
}

void SkipSpace() { while (IsSpace(Ch(pos))) pos++; }

void Expr(int level)
{
    SkipSpace();
    if (At('('))
    {
        Expr(0);
        if (!At(')')) Error("missing close paren");
    }
    else if (level <= 4 && Is("not"))
    {
        Expr(6);
    }
    else if (Test("or") || Test("and") || Test("not"))
    {
        Error("expected a primary, found an operator");
    }
    else if (IsDigit(Ch(pos)))
    {
        while (IsDigit(Ch(pos))) pos++;
    }
    else if (IsAlpha(Ch(pos)))
    {
        while (IsAlnum(Ch(pos)) || Ch(pos) == '_') pos++;
    }
    else
    {
        Error("expected a primary");
    }

    while (true) // then look for zero or more valid following operators
    {
        SkipSpace();
        if (level <= 2 && Is("or")) Expr(3);
        else if (level <= 3 && Is("and")) Expr(4);
        else if (level <= 4 && (At('=') || At('<'))) Expr(5);
        else if (level == 5 && (Ch(pos) == '=' || Ch(pos) == '<')) Error("non-associative");
        else if (level <= 6 && (At('+') || At('-'))) Expr(7);
        else if (level <= 7 && (At('*') || At('/'))) Expr(8);
        else break;
    }
}

void Parse(string source)
{
    src = source;
    pos = 0;
    try
    {
        Expr(0);
        if (pos < src.Length) Error("unexpected character following valid parse");
        stdout.Write(" true  " + src + "\n");
    }
    catch (Failed)
    {
    }
}

foreach (var raw in File.ReadAllText(path).Split('\n'))
{
    var line = raw.TrimEnd('\r');
    if (line.Length > 0) Parse(line);
}
stdout.Flush();

class Failed : Exception { }
