// Rosetta Code: Compiler/Syntax analyzer - https://rosettacode.org/wiki/Compiler/syntax_analyzer
// Transliterated from main_go.go (Rosetta Code has no C# solution). Task text: GFDL 1.3. Reads rsc/input.txt when no file is given. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.IO;
using System.Text;
using System.Text.RegularExpressions;

const int tkEOI = 0, tkMul = 1, tkDiv = 2, tkMod = 3, tkAdd = 4, tkSub = 5, tkNegate = 6, tkNot = 7, tkLss = 8,
    tkLeq = 9, tkGtr = 10, tkGeq = 11, tkEql = 12, tkNeq = 13, tkAssign = 14, tkAnd = 15, tkOr = 16, tkIf = 17,
    tkElse = 18, tkWhile = 19, tkPrint = 20, tkPutc = 21, tkLparen = 22, tkRparen = 23, tkLbrace = 24,
    tkRbrace = 25, tkSemi = 26, tkComma = 27, tkIdent = 28, tkInteger = 29, tkString = 30;

const int ndIdent = 0, ndString = 1, ndInteger = 2, ndSequence = 3, ndIf = 4, ndPrtc = 5, ndPrts = 6, ndPrti = 7,
    ndWhile = 8, ndAssign = 9, ndNegate = 10, ndNot = 11;

string[] tokenNames = { "End_of_input", "Op_multiply", "Op_divide", "Op_mod", "Op_add", "Op_subtract", "Op_negate",
    "Op_not", "Op_less", "Op_lessequal", "Op_greater", "Op_greaterequal", "Op_equal", "Op_notequal", "Op_assign",
    "Op_and", "Op_or", "Keyword_if", "Keyword_else", "Keyword_while", "Keyword_print", "Keyword_putc", "LeftParen",
    "RightParen", "LeftBrace", "RightBrace", "Semicolon", "Comma", "Identifier", "Integer", "String" };

string[] nodeNames = { "Identifier", "String", "Integer", "Sequence", "If", "Prtc", "Prts", "Prti", "While", "Assign",
    "Negate", "Not", "Multiply", "Divide", "Mod", "Add", "Subtract", "Less", "LessEqual", "Greater", "GreaterEqual",
    "Equal", "NotEqual", "And", "Or" };

// precedence per token (-1: not an operator); binary operators are 4..13, unary ones 14
int[] precedence = { -1, 13, 13, 13, 12, 12, 14, 14, 10, 10, 10, 10, 9, 9, -1, 5, 4,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 };
// node type made for each binary operator token
int[] binaryNode = { -1, 12, 13, 14, 15, 16, -1, -1, 17, 18, 19, 20, 21, 22, -1, 23, 24 };

var tokens = new List<Token>();
int pos = 0;
Token token = new Token(tkEOI, 0, 0, "");

string inName = args.Length > 0 ? args[0] : "rsc/input.txt";
var lineRe = new Regex(@"^\s*(\d+)\s+(\d+)\s+(\S+)\s*(.*)$");
foreach (var raw in File.ReadAllText(inName).Split('\n'))
{
    var line = raw.TrimEnd();
    if (line.Trim().Length == 0) continue;
    var m = lineRe.Match(line);
    if (!m.Success) ReportError(0, 0, "Bad line " + line);
    int tok = Array.IndexOf(tokenNames, m.Groups[3].Value);
    if (tok < 0) ReportError(0, 0, "Unknown token " + m.Groups[3].Value);
    tokens.Add(new Token(tok, int.Parse(m.Groups[1].Value), int.Parse(m.Groups[2].Value), m.Groups[4].Value));
}

var sb = new StringBuilder();
PrtAst(Parse(), sb);
var stdout = Console.OpenStandardOutput();
var bytes = new UTF8Encoding(false).GetBytes(sb.ToString());
stdout.Write(bytes, 0, bytes.Length);
stdout.Flush();
return 0;

static void ReportError(int line, int col, string msg)
{
    Console.Error.WriteLine($"({line}, {col}) error : {msg}");
    Environment.Exit(1);
}

bool IsBinary(int t) => precedence[t] >= 4 && precedence[t] <= 13;

void GetTok()
{
    token = pos < tokens.Count ? tokens[pos++] : new Token(tkEOI, 0, 0, "");
}

Tree MakeNode(int type, Tree? left, Tree? right = null) => new Tree(type, left, right, "");
Tree MakeLeaf(int type, string value) => new Tree(type, null, null, value);

void Expect(string msg, int s)
{
    if (token.Tok == s)
    {
        GetTok();
        return;
    }
    ReportError(token.ErrLn, token.ErrCol, $"{msg}: Expecting '{tokenNames[s]}', found '{tokenNames[token.Tok]}'");
}

Tree? Expr(int p)
{
    Tree? x = null;
    switch (token.Tok)
    {
        case tkLparen:
            x = ParenExpr();
            break;
        case tkSub:
        case tkAdd:
            {
                int op = token.Tok;
                GetTok();
                var node = Expr(precedence[tkNegate]);
                x = op == tkSub ? MakeNode(ndNegate, node) : node;
                break;
            }
        case tkNot:
            GetTok();
            x = MakeNode(ndNot, Expr(precedence[tkNot]));
            break;
        case tkIdent:
            x = MakeLeaf(ndIdent, token.Text);
            GetTok();
            break;
        case tkInteger:
            x = MakeLeaf(ndInteger, token.Text);
            GetTok();
            break;
        default:
            ReportError(token.ErrLn, token.ErrCol, $"Expecting a primary, found: {tokenNames[token.Tok]}");
            break;
    }
    while (IsBinary(token.Tok) && precedence[token.Tok] >= p)
    {
        int op = token.Tok;
        GetTok();
        var node = Expr(precedence[op] + 1);
        x = MakeNode(binaryNode[op], x, node);
    }
    return x;
}

Tree? ParenExpr()
{
    Expect("parenExpr", tkLparen);
    var t = Expr(0);
    Expect("parenExpr", tkRparen);
    return t;
}

Tree? Stmt()
{
    Tree? t = null;
    switch (token.Tok)
    {
        case tkIf:
            {
                GetTok();
                var e = ParenExpr();
                var s = Stmt();
                Tree? s2 = null;
                if (token.Tok == tkElse)
                {
                    GetTok();
                    s2 = Stmt();
                }
                t = MakeNode(ndIf, e, MakeNode(ndIf, s, s2));
                break;
            }
        case tkPutc:
            {
                GetTok();
                var e = ParenExpr();
                t = MakeNode(ndPrtc, e);
                Expect("Putc", tkSemi);
                break;
            }
        case tkPrint:
            GetTok();
            Expect("Print", tkLparen);
            while (true)
            {
                Tree e;
                if (token.Tok == tkString)
                {
                    e = MakeNode(ndPrts, MakeLeaf(ndString, token.Text));
                    GetTok();
                }
                else
                {
                    e = MakeNode(ndPrti, Expr(0));
                }
                t = MakeNode(ndSequence, t, e);
                if (token.Tok != tkComma) break;
                GetTok();
            }
            Expect("Print", tkRparen);
            Expect("Print", tkSemi);
            break;
        case tkSemi:
            GetTok();
            break;
        case tkIdent:
            {
                var v = MakeLeaf(ndIdent, token.Text);
                GetTok();
                Expect("assign", tkAssign);
                var e = Expr(0);
                t = MakeNode(ndAssign, v, e);
                Expect("assign", tkSemi);
                break;
            }
        case tkWhile:
            {
                GetTok();
                var e = ParenExpr();
                var s = Stmt();
                t = MakeNode(ndWhile, e, s);
                break;
            }
        case tkLbrace:
            GetTok();
            while (token.Tok != tkRbrace && token.Tok != tkEOI)
            {
                t = MakeNode(ndSequence, t, Stmt());
            }
            Expect("Lbrace", tkRbrace);
            break;
        case tkEOI:
            break;
        default:
            ReportError(token.ErrLn, token.ErrCol, $"expecting start of statement, found '{tokenNames[token.Tok]}'");
            break;
    }
    return t;
}

Tree? Parse()
{
    Tree? t = null;
    GetTok();
    do
    {
        t = MakeNode(ndSequence, t, Stmt());
    } while (token.Tok != tkEOI);
    return t;
}

void PrtAst(Tree? t, StringBuilder o)
{
    if (t == null)
    {
        o.Append(";\n");
    }
    else if (t.NodeType == ndIdent || t.NodeType == ndInteger || t.NodeType == ndString)
    {
        o.Append(nodeNames[t.NodeType].PadRight(14)).Append(t.Value).Append('\n');
    }
    else
    {
        o.Append(nodeNames[t.NodeType]).Append('\n');
        PrtAst(t.Left, o);
        PrtAst(t.Right, o);
    }
}

record Token(int Tok, int ErrLn, int ErrCol, string Text);

record Tree(int NodeType, Tree? Left, Tree? Right, string Value);
