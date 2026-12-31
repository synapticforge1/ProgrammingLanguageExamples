// Rosetta Code: Compiler/Preprocessor - https://rosettacode.org/wiki/Compiler/Preprocessor
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Reads the file named by the first argument, else rsc/input.txt (D59). Line by line, with the same token rules as main_py.py;
// the debug flag and the output-file argument are left out (output goes to stdout).
using System;
using System.Collections.Generic;
using System.IO;
using System.Text;

const int MAX_INCLUDE_DEPTH = 5;
var constants = new Dictionary<string, string>();
var macroParams = new Dictionary<string, string[]>();
var macroExpr = new Dictionary<string, string>();
var output = new StringBuilder();

string infile = args.Length > 0 ? args[0] : "rsc/input.txt";
Preprocess(File.ReadAllText(infile), 0);
Console.Out.Write(output.ToString());
Console.Out.Flush();

static bool IsWord(char c) => (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_';
static bool IsIdentStart(char c) => (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_';
static bool IsParamChar(char c) => IsWord(c) || c == '.' || c == ',' || c == ' ' || c == '\t';

static void Fail(string message)
{
    Console.Error.WriteLine(message);
    Environment.Exit(1);
}

// #include "file" -> file name, or null
static string? MatchInclude(string line)
{
    if (!line.StartsWith("#include", StringComparison.Ordinal)) return null;
    int i = 8;
    if (i >= line.Length || (line[i] != ' ' && line[i] != '\t')) return null;
    while (i < line.Length && (line[i] == ' ' || line[i] == '\t')) i++;
    if (i >= line.Length || line[i] != '"') return null;
    int b = ++i;
    if (i >= line.Length || !IsIdentStart(line[i])) return null;
    while (i < line.Length && (IsWord(line[i]) || line[i] == '.' || line[i] == '/')) i++;
    if (i >= line.Length || line[i] != '"') return null;
    string name = line.Substring(b, i - b);
    i++;
    while (i < line.Length && (line[i] == ' ' || line[i] == '\t')) i++;
    return i == line.Length ? name : null;
}

// #define NAME EXPR or #define NAME(PARAMS) EXPR -> (name, params or null, expr), or null
static (string, string?, string)? MatchDefine(string line)
{
    if (!line.StartsWith("#define", StringComparison.Ordinal)) return null;
    int i = 7, n = line.Length;
    if (i >= n || (line[i] != ' ' && line[i] != '\t')) return null;
    while (i < n && (line[i] == ' ' || line[i] == '\t')) i++;
    if (i >= n || !IsIdentStart(line[i])) return null;
    int b = i;
    while (i < n && IsWord(line[i])) i++;
    string name = line.Substring(b, i - b);
    string? ps = null;
    if (i < n && line[i] == '(')
    {
        int pb = ++i;
        while (i < n && IsParamChar(line[i])) i++;
        if (i >= n || line[i] != ')') return null;
        ps = line.Substring(pb, i - pb);
        i++;
    }
    if (i >= n || line[i] != ' ') return null;
    while (i < n && line[i] == ' ') i++;
    return (name, ps, line.Substring(i));
}

static string[] ParseParameters(string ps)
{
    string[] parts = ps.Split(',');
    for (int i = 0; i < parts.Length; i++) parts[i] = parts[i].Trim();
    return parts;
}

// Replaces whole words by f(word), or keeps the word when f gives null.
static string MapWords(string text, Func<string, string?> f)
{
    var res = new StringBuilder();
    for (int i = 0; i < text.Length; )
    {
        if (IsWord(text[i]))
        {
            int j = i;
            while (j < text.Length && IsWord(text[j])) j++;
            string w = text.Substring(i, j - i);
            res.Append(f(w) ?? w);
            i = j;
        }
        else res.Append(text[i++]);
    }
    return res.ToString();
}

string ExpandCall(string name, string paramText, string original)
{
    string[] a = ParseParameters(paramText);
    if (!macroParams.TryGetValue(name, out var ps) || a.Length != ps.Length) return original;
    string body = MapWords(macroExpr[name], w =>
    {
        int k = Array.LastIndexOf(ps, w);
        return k >= 0 ? a[k] : null;
    });
    return MapWords(body, w => constants.TryGetValue(w, out var c) ? c : null);
}

string ExpandLiteral(string text)
{
    var res = new StringBuilder();
    int n = text.Length;
    for (int i = 0; i < n; )
    {
        if (text[i] == '#')
        {
            int j = i + 1;
            if (j < n && IsIdentStart(text[j]))
            {
                while (j < n && IsWord(text[j])) j++;
                string name = text.Substring(i + 1, j - i - 1);
                if (j < n && text[j] == '(')
                {
                    int b = ++j;
                    while (j < n && IsParamChar(text[j])) j++;
                    if (j + 1 < n && text[j] == ')' && text[j + 1] == '#')
                    {
                        res.Append(ExpandCall(name, text.Substring(b, j - b), text.Substring(i, j + 2 - i)));
                        i = j + 2;
                        continue;
                    }
                }
            }
            res.Append('#');
            i++;
        }
        else res.Append(text[i++]);
    }
    return res.ToString();
}

void Preprocess(string source, int depth)
{
    var lines = new List<string>(source.Split('\n'));
    bool endsWithNewline = source.EndsWith('\n');
    if (lines[lines.Count - 1].Length == 0) lines.RemoveAt(lines.Count - 1);
    for (int n = 0; n < lines.Count; n++)
    {
        string line = lines[n];
        string? inc = MatchInclude(line);
        if (inc != null)
        {
            if (depth + 1 > MAX_INCLUDE_DEPTH) Fail("maximum include depth reached");
            Preprocess(File.ReadAllText(inc), depth + 1);
            continue;
        }
        var def = MatchDefine(line);
        if (def != null)
        {
            var (name, ps, expr) = def.Value;
            if (ps == null)
            {
                if (constants.ContainsKey(name)) Fail($"illegal constant redefinition '{name}'");
                constants[name] = expr;
            }
            else
            {
                if (macroParams.ContainsKey(name)) Fail($"illegal macro redefinition '{name}'");
                macroParams[name] = ParseParameters(ps);
                macroExpr[name] = expr;
            }
            continue;
        }
        output.Append(ExpandLiteral(line));
        if (n < lines.Count - 1 || endsWithNewline) output.Append('\n');
    }
}
