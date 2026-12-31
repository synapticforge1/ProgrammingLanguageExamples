// Rosetta Code: Compiler/Syntax analyzer - https://rosettacode.org/wiki/Compiler/syntax_analyzer
// Transliterated from main_go.go (Rosetta Code has no C++ solution). Task text: GFDL 1.3. Reads rsc/input.txt when no file is given. See ATTRIBUTION.md.
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <memory>
#include <sstream>
#include <string>
#include <vector>

enum Tok {
    tkEOI, tkMul, tkDiv, tkMod, tkAdd, tkSub, tkNegate, tkNot, tkLss, tkLeq, tkGtr, tkGeq, tkEql, tkNeq, tkAssign,
    tkAnd, tkOr, tkIf, tkElse, tkWhile, tkPrint, tkPutc, tkLparen, tkRparen, tkLbrace, tkRbrace, tkSemi, tkComma,
    tkIdent, tkInteger, tkString
};

enum Nd {
    ndIdent, ndString, ndInteger, ndSequence, ndIf, ndPrtc, ndPrts, ndPrti, ndWhile, ndAssign, ndNegate, ndNot,
    ndMul, ndDiv, ndMod, ndAdd, ndSub, ndLss, ndLeq, ndGtr, ndGeq, ndEql, ndNeq, ndAnd, ndOr
};

static const char *TOKEN_NAMES[] = {"End_of_input", "Op_multiply", "Op_divide", "Op_mod", "Op_add", "Op_subtract",
    "Op_negate", "Op_not", "Op_less", "Op_lessequal", "Op_greater", "Op_greaterequal", "Op_equal", "Op_notequal",
    "Op_assign", "Op_and", "Op_or", "Keyword_if", "Keyword_else", "Keyword_while", "Keyword_print", "Keyword_putc",
    "LeftParen", "RightParen", "LeftBrace", "RightBrace", "Semicolon", "Comma", "Identifier", "Integer", "String"};

static const char *NODE_NAMES[] = {"Identifier", "String", "Integer", "Sequence", "If", "Prtc", "Prts", "Prti",
    "While", "Assign", "Negate", "Not", "Multiply", "Divide", "Mod", "Add", "Subtract", "Less", "LessEqual",
    "Greater", "GreaterEqual", "Equal", "NotEqual", "And", "Or"};

// precedence per token (-1: not an operator); binary operators are 4..13, unary ones 14
static const int PRECEDENCE[] = {-1, 13, 13, 13, 12, 12, 14, 14, 10, 10, 10, 10, 9, 9, -1, 5, 4,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1};
// node type made for each binary operator token
static const int BINARY_NODE[] = {-1, ndMul, ndDiv, ndMod, ndAdd, ndSub, -1, -1, ndLss, ndLeq, ndGtr, ndGeq,
    ndEql, ndNeq, -1, ndAnd, ndOr};

static bool is_binary(int t) { return PRECEDENCE[t] >= 4 && PRECEDENCE[t] <= 13; }

struct Token {
    int tok = tkEOI;
    int err_ln = 0, err_col = 0;
    std::string text;
};

struct Tree {
    int node_type;
    std::unique_ptr<Tree> left, right;
    std::string value;
};
using Node = std::unique_ptr<Tree>;

static std::vector<Token> tokens;
static size_t pos = 0;
static Token token;

[[noreturn]] static void report_error(int line, int col, const std::string &msg) {
    fprintf(stderr, "(%d, %d) error : %s\n", line, col, msg.c_str());
    exit(1);
}

static void load_tokens(std::istream &in) {
    std::string line;
    while (std::getline(in, line)) {
        while (!line.empty() && (line.back() == ' ' || line.back() == '\t' || line.back() == '\r')) line.pop_back();
        std::istringstream ss(line);
        Token t;
        std::string name;
        if (!(ss >> t.err_ln >> t.err_col >> name)) {
            if (line.empty()) continue;
            report_error(0, 0, "Bad line " + line);
        }
        int found = -1;
        for (int i = 0; i < 31; i++)
            if (name == TOKEN_NAMES[i]) found = i;
        if (found < 0) report_error(0, 0, "Unknown token " + name);
        t.tok = found;
        std::getline(ss >> std::ws, t.text);
        tokens.push_back(t);
    }
}

static void get_tok() {
    if (pos < tokens.size()) token = tokens[pos++];
    else token = Token();
}

static Node make_node(int type, Node left = nullptr, Node right = nullptr) {
    return std::make_unique<Tree>(Tree{type, std::move(left), std::move(right), ""});
}

static Node make_leaf(int type, const std::string &value) {
    return std::make_unique<Tree>(Tree{type, nullptr, nullptr, value});
}

static void expect(const char *msg, int s) {
    if (token.tok == s) {
        get_tok();
        return;
    }
    report_error(token.err_ln, token.err_col,
        std::string(msg) + ": Expecting '" + TOKEN_NAMES[s] + "', found '" + TOKEN_NAMES[token.tok] + "'");
}

static Node expr(int p);
static Node stmt();

static Node paren_expr() {
    expect("paren_expr", tkLparen);
    Node t = expr(0);
    expect("paren_expr", tkRparen);
    return t;
}

static Node expr(int p) {
    Node x;
    switch (token.tok) {
    case tkLparen:
        x = paren_expr();
        break;
    case tkSub:
    case tkAdd: {
        int op = token.tok;
        get_tok();
        Node node = expr(PRECEDENCE[tkNegate]);
        x = op == tkSub ? make_node(ndNegate, std::move(node)) : std::move(node);
        break;
    }
    case tkNot:
        get_tok();
        x = make_node(ndNot, expr(PRECEDENCE[tkNot]));
        break;
    case tkIdent:
        x = make_leaf(ndIdent, token.text);
        get_tok();
        break;
    case tkInteger:
        x = make_leaf(ndInteger, token.text);
        get_tok();
        break;
    default:
        report_error(token.err_ln, token.err_col, std::string("Expecting a primary, found: ") + TOKEN_NAMES[token.tok]);
    }
    while (is_binary(token.tok) && PRECEDENCE[token.tok] >= p) {
        int op = token.tok;
        get_tok();
        Node node = expr(PRECEDENCE[op] + 1);
        x = make_node(BINARY_NODE[op], std::move(x), std::move(node));
    }
    return x;
}

static Node stmt() {
    Node t;
    switch (token.tok) {
    case tkIf: {
        get_tok();
        Node e = paren_expr();
        Node s = stmt();
        Node s2;
        if (token.tok == tkElse) {
            get_tok();
            s2 = stmt();
        }
        t = make_node(ndIf, std::move(e), make_node(ndIf, std::move(s), std::move(s2)));
        break;
    }
    case tkPutc: {
        get_tok();
        Node e = paren_expr();
        t = make_node(ndPrtc, std::move(e));
        expect("Putc", tkSemi);
        break;
    }
    case tkPrint:
        get_tok();
        expect("Print", tkLparen);
        for (;;) {
            Node e;
            if (token.tok == tkString) {
                e = make_node(ndPrts, make_leaf(ndString, token.text));
                get_tok();
            } else {
                e = make_node(ndPrti, expr(0));
            }
            t = make_node(ndSequence, std::move(t), std::move(e));
            if (token.tok != tkComma) break;
            get_tok();
        }
        expect("Print", tkRparen);
        expect("Print", tkSemi);
        break;
    case tkSemi:
        get_tok();
        break;
    case tkIdent: {
        Node v = make_leaf(ndIdent, token.text);
        get_tok();
        expect("assign", tkAssign);
        Node e = expr(0);
        t = make_node(ndAssign, std::move(v), std::move(e));
        expect("assign", tkSemi);
        break;
    }
    case tkWhile: {
        get_tok();
        Node e = paren_expr();
        Node s = stmt();
        t = make_node(ndWhile, std::move(e), std::move(s));
        break;
    }
    case tkLbrace:
        get_tok();
        while (token.tok != tkRbrace && token.tok != tkEOI) t = make_node(ndSequence, std::move(t), stmt());
        expect("Lbrace", tkRbrace);
        break;
    case tkEOI:
        break;
    default:
        report_error(token.err_ln, token.err_col,
            std::string("expecting start of statement, found '") + TOKEN_NAMES[token.tok] + "'");
    }
    return t;
}

static Node parse() {
    Node t;
    get_tok();
    do {
        t = make_node(ndSequence, std::move(t), stmt());
    } while (token.tok != tkEOI);
    return t;
}

static void prt_ast(const Tree *t) {
    if (!t) {
        printf(";\n");
    } else if (t->node_type == ndIdent || t->node_type == ndInteger || t->node_type == ndString) {
        printf("%-14s%s\n", NODE_NAMES[t->node_type], t->value.c_str());
    } else {
        printf("%s\n", NODE_NAMES[t->node_type]);
        prt_ast(t->left.get());
        prt_ast(t->right.get());
    }
}

int main(int argc, char *argv[]) {
    std::ifstream in(argc > 1 ? argv[1] : "rsc/input.txt");
    if (!in) report_error(0, 0, "Can't open input");
    load_tokens(in);
    Node t = parse();
    prt_ast(t.get());
    return 0;
}
