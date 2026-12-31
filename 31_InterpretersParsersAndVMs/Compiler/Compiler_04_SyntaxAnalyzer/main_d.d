// Rosetta Code: Compiler/Syntax analyzer - https://rosettacode.org/wiki/Compiler/syntax_analyzer
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data (reads rsc/input.txt when no file is given). See ATTRIBUTION.md.
import std.meta : aliasSeqOf;

string use(string type, Names...)()
{
    string res;
    foreach (n; Names)
    {
        res ~= "alias " ~ n ~ " = " ~ type ~ "." ~ n ~ ";\n";
    }
    return res;
}

alias TokMembers = aliasSeqOf!([__traits(allMembers, TokenType)]);
alias NodeMembers = aliasSeqOf!([__traits(allMembers, NodeType)]);

mixin(use!("TokenType", TokMembers));
mixin(use!("NodeType", NodeMembers));

enum TokenType
{
    tk_EOI,
    tk_Mul,
    tk_Div,
    tk_Mod,
    tk_Add,
    tk_Sub,
    tk_Negate,
    tk_Not,
    tk_Lss,
    tk_Leq,
    tk_Gtr,
    tk_Geq,
    tk_Eql,
    tk_Neq,
    tk_Assign,
    tk_And,
    tk_Or,
    tk_If,
    tk_Else,
    tk_While,
    tk_Print,
    tk_Putc,
    tk_Lparen,
    tk_Rparen,
    tk_Lbrace,
    tk_Rbrace,
    tk_Semi,
    tk_Comma,
    tk_Ident,
    tk_Integer,
    tk_String
}

enum NodeType
{
    nil = -1,
    nd_Ident = 0,
    nd_String,
    nd_Integer,
    nd_Sequence,
    nd_If,
    nd_Prtc,
    nd_Prts,
    nd_Prti,
    nd_While,
    nd_Assign,
    nd_Negate,
    nd_Not,
    nd_Mul,
    nd_Div,
    nd_Mod,
    nd_Add,
    nd_Sub,
    nd_Lss,
    nd_Leq,
    nd_Gtr,
    nd_Geq,
    nd_Eql,
    nd_Neq,
    nd_And,
    nd_Or
}

struct TokS
{
    TokenType tok;
    int err_ln;
    int err_col;
    string text; // ident or string literal or integer value 
}

struct Tree
{
    NodeType node_type;
    Tree* left;
    Tree* right;
    string value;
}

// dependency: Ordered by tok, must remain in same order as TokenType enum
struct Attribute
{
    string text, enum_text;
    TokenType tok;
    bool right_associative, is_binary, is_unary;
    int precedence;
    NodeType node_type;
}

Attribute[32] atr = [
    {"EOI", "End_of_input", tk_EOI, false, false, false, -1, nil},
    {"*", "Op_multiply", tk_Mul, false, true, false, 13, nd_Mul},
    {"/", "Op_divide", tk_Div, false, true, false, 13, nd_Div},
    {"%", "Op_mod", tk_Mod, false, true, false, 13, nd_Mod},
    {"+", "Op_add", tk_Add, false, true, false, 12, nd_Add},
    {"-", "Op_subtract", tk_Sub, false, true, false, 12, nd_Sub},
    {"-", "Op_negate", tk_Negate, false, false, true, 14, nd_Negate},
    {"!", "Op_not", tk_Not, false, false, true, 14, nd_Not},
    {"<", "Op_less", tk_Lss, false, true, false, 10, nd_Lss},
    {"<=", "Op_lessequal", tk_Leq, false, true, false, 10, nd_Leq},
    {">", "Op_greater", tk_Gtr, false, true, false, 10, nd_Gtr},
    {">=", "Op_greaterequal", tk_Geq, false, true, false, 10, nd_Geq},
    {"==", "Op_equal", tk_Eql, false, true, false, 9, nd_Eql},
    {"!=", "Op_notequal", tk_Neq, false, true, false, 9, nd_Neq},
    {"=", "Op_assign", tk_Assign, false, false, false, -1, nd_Assign},
    {"&&", "Op_and", tk_And, false, true, false, 5, nd_And},
    {"||", "Op_or", tk_Or, false, true, false, 4, nd_Or},
    {"if", "Keyword_if", tk_If, false, false, false, -1, nd_If},
    {"else", "Keyword_else", tk_Else, false, false, false, -1, nil},
    {"while", "Keyword_while", tk_While, false, false, false, -1, nd_While},
    {"print", "Keyword_print", tk_Print, false, false, false, -1, nil},
    {"putc", "Keyword_putc", tk_Putc, false, false, false, -1, nil},
    {"(", "LeftParen", tk_Lparen, false, false, false, -1, nil},
    {")", "RightParen", tk_Rparen, false, false, false, -1, nil},
    {"{", "LeftBrace", tk_Lbrace, false, false, false, -1, nil},
    {"}", "RightBrace", tk_Rbrace, false, false, false, -1, nil},
    {";", "Semicolon", tk_Semi, false, false, false, -1, nil},
    {",", "Comma", tk_Comma, false, false, false, -1, nil},
    {"Ident", "Identifier", tk_Ident, false, false, false, -1, nd_Ident},
    {
        "Integer literal", "Integer", tk_Integer, false, false, false, -1, nd_Integer
    },
    {"String literal", "String", tk_String, false, false, false, -1, nd_String},
];

string[] DisplayNodes = [
    "Identifier", "String", "Integer", "Sequence", "If", "Prtc",
    "Prts", "Prti", "While", "Assign", "Negate", "Not", "Multiply", "Divide",
    "Mod",
    "Add", "Subtract", "Less", "LessEqual", "Greater", "GreaterEqual", "Equal",
    "NotEqual", "And", "Or"
];

import core.stdc.stdlib : exit;
import std.format : format;
import io = std.stdio;

// ok, exiting does not cause unexpected behavior.
void error(Args...)(int err_line, int err_col, in char[] fmt, in Args args)
@trusted
{
    auto buf = format(fmt, args);
    io.writefln("(%s, %s) error: %s\n", err_line, err_col, buf);

    exit(1);
}

string readLine() @safe
{
    string text = source_fp.readln();
    // remove newline that readln incldues.
    if (text.length > 0)
        return text[0 .. $ - 1];
    return null;
}

TokenType get_enum(in char[] name) @safe
{ // return internal version of name
    foreach (ref val; atr)
    {
        if (val.enum_text == name)
            return val.tok;
    }
    error(0, 0, "Unknown token %s\n", name);
    return tk_EOI;
}

import std.string : stripRight;
import std.array : split;
import std.conv : to;

TokS gettok() @safe
{
    TokS token;
    string yytext = readLine();
    yytext = stripRight(yytext);
    // [ ]*{lineno}[ ]+{colno}[ ]+token[ ]+optional

    // get line and column
    string[] fields = yytext.split();
    tok.err_ln = to!int(fields[0]);
    tok.err_col = to!int(fields[1]);

    // get the token name
    token.tok = get_enum(fields[2]);
    if (fields.length < 4)
        return token;
    // no need to remove trailing whitespace
    // split function already removes that.
    if (fields[3][0] != '"')
    {
        token.text = fields[3].dup;
    }
    else
    {
        // hack so that the whitespace in values of strings
        // dont get removed
        size_t i = 0;
        for (; yytext[i] != '"'; i++)
        {
        }
        token.text = yytext[i .. $].dup;
    }
    return token;
}

Tree* make_node(in NodeType node_type, Tree* left, Tree* right) @safe
{
    Tree* t = new Tree;
    t.node_type = node_type;
    t.left = left;
    t.right = right;
    return t;
}

Tree* make_leaf(in NodeType node_type, in char[] value) @safe
{
    Tree* t = new Tree;
    t.node_type = node_type;
    t.value = value.dup;
    return t;
}

void expect(in char[] msg, in TokenType s) @safe
{
    if (tok.tok == s)
    {
        tok = gettok();
        return;
    }
    error(tok.err_ln, tok.err_col, "%s: Expecting '%s', found '%s'\n",
        msg, atr[s].text, atr[tok.tok].text);
}

Tree* expr(int p) @safe
{
    Tree* x = null, node = null;
    TokenType op = void;

    switch (tok.tok)
    {
    case tk_Lparen:
        x = paren_expr();
        break;
    case tk_Sub, tk_Add:
        op = tok.tok;
        tok = gettok();
        node = expr(atr[tk_Negate].precedence);
        x = (op == tk_Sub) ? make_node(nd_Negate, node, null) : node;
        break;
    case tk_Not:
        tok = gettok();
        x = make_node(nd_Not, expr(atr[tk_Not].precedence), null);
        break;
    case tk_Ident:
        x = make_leaf(nd_Ident, tok.text);
        tok = gettok();
        break;
    case tk_Integer:
        x = make_leaf(nd_Integer, tok.text);
        tok = gettok();
        break;
    default:
        error(tok.err_ln, tok.err_col, "Expecting a primary, found: %s\n", atr[tok.tok].text);
    }

    while (atr[tok.tok].is_binary && atr[tok.tok].precedence >= p)
    {
        TokenType op_ = tok.tok;

        tok = gettok();

        int q = atr[op_].precedence;
        if (!atr[op_].right_associative)
            q++;

        node = expr(q);
        x = make_node(atr[op_].node_type, x, node);
    }
    return x;
}

Tree* paren_expr() @safe
{
    expect("paren_expr", tk_Lparen);
    Tree* t = expr(0);
    expect("paren_expr", tk_Rparen);
    return t;
}

Tree* stmt() @safe
{
    Tree* t = null, v = null, e = null, s = null, s2 = null;

    switch (tok.tok)
    {
    case tk_If:
        tok = gettok();
        e = paren_expr();
        s = stmt();
        s2 = null;
        if (tok.tok == tk_Else)
        {
            tok = gettok();
            s2 = stmt();
        }
        t = make_node(nd_If, e, make_node(nd_If, s, s2));
        break;
    case tk_Putc:
        tok = gettok();
        e = paren_expr();
        t = make_node(nd_Prtc, e, null);
        expect("Putc", tk_Semi);
        break;
    case tk_Print: /* print '(' expr {',' expr} ')' */
        tok = gettok();
        for (expect("Print", tk_Lparen);; expect("Print", tk_Comma))
        {
            if (tok.tok == tk_String)
            {
                e = make_node(nd_Prts, make_leaf(nd_String, tok.text), null);
                tok = gettok();
            }
            else
                e = make_node(nd_Prti, expr(0), null);

            t = make_node(nd_Sequence, t, e);
            if (tok.tok != tk_Comma)
                break;
            /* I think there's should be "tok = gettok();" in this line - hinjolicious */
        }
        expect("Print", tk_Rparen);
        expect("Print", tk_Semi);
        break;
    case tk_Semi:
        tok = gettok();
        break;
    case tk_Ident:
        v = make_leaf(nd_Ident, tok.text);
        tok = gettok();
        expect("assign", tk_Assign);
        e = expr(0);
        t = make_node(nd_Assign, v, e);
        expect("assign", tk_Semi);
        break;
    case tk_While:
        tok = gettok();
        e = paren_expr();
        s = stmt();
        t = make_node(nd_While, e, s);
        break;
    case tk_Lbrace: /* {stmt} */ 
        for (expect("Lbrace", tk_Lbrace); tok.tok != tk_Rbrace && tok.tok != tk_EOI;)
            t = make_node(nd_Sequence, t, stmt());

        expect("Lbrace", tk_Rbrace);
        break;
    case tk_EOI:
        break;
    default:
        error(tok.err_ln, tok.err_col, "expecting start of statement, found '%s'\n", atr[tok.tok]
                .text);
    }
    return t;
}

Tree* parse() @safe
{
    Tree* t = null;
    tok = gettok();
    do
    {
        t = make_node(nd_Sequence, t, stmt());
    } while (t != null && tok.tok != tk_EOI);
    return t;
}

void prt_ast(in Tree* t) @safe
{
    if (t == null) {
        io.writeln(";");
        return;
    }
    io.writef("%-14s", DisplayNodes[t.node_type]);
    if (t.node_type == nd_Ident || t.node_type == nd_Integer || t.node_type == nd_String)
    {
        io.writeln(t.value);
    }
    else
    {
        io.writeln();
        prt_ast(t.left);
        prt_ast(t.right);
    }

}
TokS tok;

import std.stdio : File;

void init_io(File* fp, File std, in char[] mode, string fn) @safe
{
    if (fn.length == 0)
        *fp = std;
    else
        (*fp).open(fn, mode);
}

File source_fp;
File dest_fp;

void main(string[] args) {
    auto argc = args.length;
    init_io(&source_fp, io.stdin, "r", argc > 1 ? args[1] : "rsc/input.txt");
    init_io(&dest_fp, io.stdout, "wb", argc > 2 ? args[2] : "");
    prt_ast(parse());
}
