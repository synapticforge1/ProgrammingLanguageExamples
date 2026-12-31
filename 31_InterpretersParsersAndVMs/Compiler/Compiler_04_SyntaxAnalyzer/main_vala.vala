// Rosetta Code: Compiler/Syntax analyzer - https://rosettacode.org/wiki/Compiler/syntax_analyzer
// Transliterated from main_go.go (Rosetta Code has no Vala solution). Task text: GFDL 1.3. Reads rsc/input.txt when no file is given. See ATTRIBUTION.md.
const int tkEOI = 0;
const int tkSub = 5;
const int tkAdd = 4;
const int tkNegate = 6;
const int tkNot = 7;
const int tkAssign = 14;
const int tkIf = 17;
const int tkElse = 18;
const int tkWhile = 19;
const int tkPrint = 20;
const int tkPutc = 21;
const int tkLparen = 22;
const int tkRparen = 23;
const int tkLbrace = 24;
const int tkRbrace = 25;
const int tkSemi = 26;
const int tkComma = 27;
const int tkIdent = 28;
const int tkInteger = 29;
const int tkString = 30;

const int ndIdent = 0;
const int ndString = 1;
const int ndInteger = 2;
const int ndSequence = 3;
const int ndIf = 4;
const int ndPrtc = 5;
const int ndPrts = 6;
const int ndPrti = 7;
const int ndWhile = 8;
const int ndAssign = 9;
const int ndNegate = 10;
const int ndNot = 11;

const string[] TOKEN_NAMES = { "End_of_input", "Op_multiply", "Op_divide", "Op_mod", "Op_add", "Op_subtract",
    "Op_negate", "Op_not", "Op_less", "Op_lessequal", "Op_greater", "Op_greaterequal", "Op_equal", "Op_notequal",
    "Op_assign", "Op_and", "Op_or", "Keyword_if", "Keyword_else", "Keyword_while", "Keyword_print", "Keyword_putc",
    "LeftParen", "RightParen", "LeftBrace", "RightBrace", "Semicolon", "Comma", "Identifier", "Integer", "String" };

const string[] NODE_NAMES = { "Identifier", "String", "Integer", "Sequence", "If", "Prtc", "Prts", "Prti", "While",
    "Assign", "Negate", "Not", "Multiply", "Divide", "Mod", "Add", "Subtract", "Less", "LessEqual", "Greater",
    "GreaterEqual", "Equal", "NotEqual", "And", "Or" };

// precedence per token (-1: not an operator); binary operators are 4..13, unary ones 14
const int[] PRECEDENCE = { -1, 13, 13, 13, 12, 12, 14, 14, 10, 10, 10, 10, 9, 9, -1, 5, 4,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 };
// node type made for each binary operator token
const int[] BINARY_NODE = { -1, 12, 13, 14, 15, 16, -1, -1, 17, 18, 19, 20, 21, 22, -1, 23, 24 };

bool is_binary(int t) {
    return PRECEDENCE[t] >= 4 && PRECEDENCE[t] <= 13;
}

class Token {
    public int tok;
    public int err_ln;
    public int err_col;
    public string text;
    public Token(int tok, int err_ln, int err_col, string text) {
        this.tok = tok;
        this.err_ln = err_ln;
        this.err_col = err_col;
        this.text = text;
    }
}

class Tree {
    public int node_type;
    public Tree? left;
    public Tree? right;
    public string value;
    public Tree(int node_type, Tree? left, Tree? right, string value) {
        this.node_type = node_type;
        this.left = left;
        this.right = right;
        this.value = value;
    }
}

Token[] tokens;
int pos = 0;
Token token;

void report_error(int line, int col, string msg) {
    stderr.printf("(%d, %d) error : %s\n", line, col, msg);
    Process.exit(1);
}

int index_of_name(string name) {
    for (int i = 0; i < TOKEN_NAMES.length; i++) {
        if (TOKEN_NAMES[i] == name) {
            return i;
        }
    }
    return -1;
}

void load_tokens(string text) {
    Token[] list = {};
    foreach (unowned string raw in text.split("\n")) {
        string line = raw.strip();
        if (line == "") {
            continue;
        }
        // {lineno} {colno} token optional, separated by runs of spaces
        string rest = line;
        string[] f = {};
        for (int i = 0; i < 3; i++) {
            rest = rest.chug();
            int j = 0;
            while (j < rest.length && rest[j] != ' ' && rest[j] != '\t') {
                j++;
            }
            f += rest.substring(0, j);
            rest = rest.substring(j);
        }
        rest = rest.chug();
        int tok = index_of_name(f[2]);
        if (tok < 0) {
            report_error(0, 0, "Unknown token " + f[2]);
        }
        list += new Token(tok, int.parse(f[0]), int.parse(f[1]), rest);
    }
    tokens = list;
}

void get_tok() {
    if (pos < tokens.length) {
        token = tokens[pos];
        pos++;
    } else {
        token = new Token(tkEOI, 0, 0, "");
    }
}

Tree make_node(int type, Tree? left, Tree? right = null) {
    return new Tree(type, left, right, "");
}

Tree make_leaf(int type, string value) {
    return new Tree(type, null, null, value);
}

void expect(string msg, int s) {
    if (token.tok == s) {
        get_tok();
        return;
    }
    report_error(token.err_ln, token.err_col,
        "%s: Expecting '%s', found '%s'".printf(msg, TOKEN_NAMES[s], TOKEN_NAMES[token.tok]));
}

Tree? expr(int p) {
    Tree? x = null;
    if (token.tok == tkLparen) {
        x = paren_expr();
    } else if (token.tok == tkSub || token.tok == tkAdd) {
        int op = token.tok;
        get_tok();
        Tree? node = expr(PRECEDENCE[tkNegate]);
        x = (op == tkSub) ? make_node(ndNegate, node) : node;
    } else if (token.tok == tkNot) {
        get_tok();
        x = make_node(ndNot, expr(PRECEDENCE[tkNot]));
    } else if (token.tok == tkIdent) {
        x = make_leaf(ndIdent, token.text);
        get_tok();
    } else if (token.tok == tkInteger) {
        x = make_leaf(ndInteger, token.text);
        get_tok();
    } else {
        report_error(token.err_ln, token.err_col, "Expecting a primary, found: " + TOKEN_NAMES[token.tok]);
    }
    while (is_binary(token.tok) && PRECEDENCE[token.tok] >= p) {
        int op = token.tok;
        get_tok();
        Tree? node = expr(PRECEDENCE[op] + 1);
        x = make_node(BINARY_NODE[op], x, node);
    }
    return x;
}

Tree? paren_expr() {
    expect("parenExpr", tkLparen);
    Tree? t = expr(0);
    expect("parenExpr", tkRparen);
    return t;
}

Tree? stmt() {
    Tree? t = null;
    if (token.tok == tkIf) {
        get_tok();
        Tree? e = paren_expr();
        Tree? s = stmt();
        Tree? s2 = null;
        if (token.tok == tkElse) {
            get_tok();
            s2 = stmt();
        }
        t = make_node(ndIf, e, make_node(ndIf, s, s2));
    } else if (token.tok == tkPutc) {
        get_tok();
        Tree? e = paren_expr();
        t = make_node(ndPrtc, e);
        expect("Putc", tkSemi);
    } else if (token.tok == tkPrint) {
        get_tok();
        expect("Print", tkLparen);
        while (true) {
            Tree e;
            if (token.tok == tkString) {
                e = make_node(ndPrts, make_leaf(ndString, token.text));
                get_tok();
            } else {
                e = make_node(ndPrti, expr(0));
            }
            t = make_node(ndSequence, t, e);
            if (token.tok != tkComma) {
                break;
            }
            get_tok();
        }
        expect("Print", tkRparen);
        expect("Print", tkSemi);
    } else if (token.tok == tkSemi) {
        get_tok();
    } else if (token.tok == tkIdent) {
        Tree v = make_leaf(ndIdent, token.text);
        get_tok();
        expect("assign", tkAssign);
        Tree? e = expr(0);
        t = make_node(ndAssign, v, e);
        expect("assign", tkSemi);
    } else if (token.tok == tkWhile) {
        get_tok();
        Tree? e = paren_expr();
        Tree? s = stmt();
        t = make_node(ndWhile, e, s);
    } else if (token.tok == tkLbrace) {
        get_tok();
        while (token.tok != tkRbrace && token.tok != tkEOI) {
            t = make_node(ndSequence, t, stmt());
        }
        expect("Lbrace", tkRbrace);
    } else if (token.tok == tkEOI) {
        // nothing
    } else {
        report_error(token.err_ln, token.err_col, "expecting start of statement, found '" + TOKEN_NAMES[token.tok] + "'");
    }
    return t;
}

Tree? parse() {
    Tree? t = null;
    get_tok();
    do {
        t = make_node(ndSequence, t, stmt());
    } while (token.tok != tkEOI);
    return t;
}

void prt_ast(Tree? t, StringBuilder o) {
    if (t == null) {
        o.append(";\n");
    } else if (t.node_type == ndIdent || t.node_type == ndInteger || t.node_type == ndString) {
        o.append("%-14s%s\n".printf(NODE_NAMES[t.node_type], t.value));
    } else {
        o.append(NODE_NAMES[t.node_type]).append("\n");
        prt_ast(t.left, o);
        prt_ast(t.right, o);
    }
}

int main(string[] args) {
    string in_name = args.length > 1 ? args[1] : "rsc/input.txt";
    string text;
    try {
        FileUtils.get_contents(in_name, out text);
    } catch (FileError e) {
        report_error(0, 0, "Can't open " + in_name);
        return 1;
    }
    load_tokens(text);
    var o = new StringBuilder();
    prt_ast(parse(), o);
    print("%s", o.str);
    return 0;
}
