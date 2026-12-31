// Rosetta Code: Compiler/Preprocessor - https://rosettacode.org/wiki/Compiler/Preprocessor
// Transliterated from main_py.py (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads the file named by the first argument, else rsc/input.txt (D59). Line by line, with the same token rules as main_py.py;
// the debug flag and the output-file argument are left out (output goes to stdout).
import core.stdc.stdlib : exit;
import std.array : appender, Appender, split;
import std.file : readText;
import std.stdio : stderr, write;
import std.string : startsWith, endsWith, strip;

enum maxIncludeDepth = 5;

struct Macro
{
    string[] params;
    string expr;
}

string[string] constants;
Macro[string] macros;
Appender!string output;

bool isWord(char c) { return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_'; }
bool isIdentStart(char c) { return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_'; }
bool isParamChar(char c) { return isWord(c) || c == '.' || c == ',' || c == ' ' || c == '\t'; }

void fail(string message)
{
    stderr.writeln(message);
    exit(1);
}

// #include "file" -> file name, or null
string matchInclude(string line)
{
    if (!line.startsWith("#include")) return null;
    size_t i = 8, n = line.length;
    if (i >= n || (line[i] != ' ' && line[i] != '\t')) return null;
    while (i < n && (line[i] == ' ' || line[i] == '\t')) i++;
    if (i >= n || line[i] != '"') return null;
    i++;
    size_t b = i;
    if (i >= n || !isIdentStart(line[i])) return null;
    while (i < n && (isWord(line[i]) || line[i] == '.' || line[i] == '/')) i++;
    if (i >= n || line[i] != '"') return null;
    string name = line[b .. i];
    i++;
    while (i < n && (line[i] == ' ' || line[i] == '\t')) i++;
    return i == n ? name : null;
}

// #define NAME EXPR or #define NAME(PARAMS) EXPR
bool matchDefine(string line, out string name, out string params, out bool hasParams, out string expr)
{
    if (!line.startsWith("#define")) return false;
    size_t i = 7, n = line.length;
    if (i >= n || (line[i] != ' ' && line[i] != '\t')) return false;
    while (i < n && (line[i] == ' ' || line[i] == '\t')) i++;
    if (i >= n || !isIdentStart(line[i])) return false;
    size_t b = i;
    while (i < n && isWord(line[i])) i++;
    string nm = line[b .. i];
    string ps;
    bool has = false;
    if (i < n && line[i] == '(')
    {
        i++;
        size_t pb = i;
        while (i < n && isParamChar(line[i])) i++;
        if (i >= n || line[i] != ')') return false;
        ps = line[pb .. i];
        has = true;
        i++;
    }
    if (i >= n || line[i] != ' ') return false;
    while (i < n && line[i] == ' ') i++;
    name = nm;
    params = ps;
    hasParams = has;
    expr = line[i .. $];
    return true;
}

string[] parseParameters(string params)
{
    string[] parts = params.split(",");
    foreach (ref p; parts) p = p.strip();
    return parts;
}

// Replaces whole words by the macro's argument (useParams) or the constant of that name.
string mapWords(string text, string[] params, string[] args, bool useParams)
{
    auto res = appender!string();
    size_t i = 0, n = text.length;
    while (i < n)
    {
        if (isWord(text[i]))
        {
            size_t j = i;
            while (j < n && isWord(text[j])) j++;
            string w = text[i .. j];
            string rep = w;
            if (useParams)
            {
                for (size_t k = params.length; k-- > 0;)
                {
                    if (params[k] == w) { rep = args[k]; break; }
                }
            }
            else if (auto c = w in constants)
                rep = *c;
            res.put(rep);
            i = j;
        }
        else
        {
            res.put(text[i]);
            i++;
        }
    }
    return res.data;
}

string expandCall(string name, string paramText, string original)
{
    string[] args = parseParameters(paramText);
    auto m = name in macros;
    if (m is null || args.length != m.params.length) return original;
    string body_ = mapWords(m.expr, m.params, args, true);
    return mapWords(body_, null, null, false);
}

string expandLiteral(string text)
{
    auto res = appender!string();
    size_t n = text.length, i = 0;
    while (i < n)
    {
        if (text[i] == '#')
        {
            size_t j = i + 1;
            if (j < n && isIdentStart(text[j]))
            {
                while (j < n && isWord(text[j])) j++;
                string name = text[i + 1 .. j];
                if (j < n && text[j] == '(')
                {
                    j++;
                    size_t b = j;
                    while (j < n && isParamChar(text[j])) j++;
                    if (j + 1 < n && text[j] == ')' && text[j + 1] == '#')
                    {
                        res.put(expandCall(name, text[b .. j], text[i .. j + 2]));
                        i = j + 2;
                        continue;
                    }
                }
            }
            res.put('#');
            i++;
        }
        else
        {
            res.put(text[i]);
            i++;
        }
    }
    return res.data;
}

void preprocess(string source, int depth)
{
    string[] lines = source.split("\n");
    bool endsWithNewline = source.endsWith("\n");
    if (lines[$ - 1].length == 0) lines = lines[0 .. $ - 1];
    foreach (n, line; lines)
    {
        string inc = matchInclude(line);
        if (inc !is null)
        {
            if (depth + 1 > maxIncludeDepth) fail("maximum include depth reached");
            preprocess(readText(inc), depth + 1);
            continue;
        }
        string name, ps, expr;
        bool hasParams;
        if (matchDefine(line, name, ps, hasParams, expr))
        {
            if (!hasParams)
            {
                if (name in constants) fail("illegal constant redefinition '" ~ name ~ "'");
                constants[name] = expr;
            }
            else
            {
                if (name in macros) fail("illegal macro redefinition '" ~ name ~ "'");
                macros[name] = Macro(parseParameters(ps), expr);
            }
            continue;
        }
        output.put(expandLiteral(line));
        if (n < lines.length - 1 || endsWithNewline) output.put('\n');
    }
}

void main(string[] args)
{
    string infile = args.length > 1 ? args[1] : "rsc/input.txt";
    output = appender!string();
    preprocess(readText(infile), 0);
    write(output.data);
}
