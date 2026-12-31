// Rosetta Code: Compiler/Lexical analyzer - https://rosettacode.org/wiki/Compiler/lexical_analyzer
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const string[] ALL_SYMS = {
    "End_of_input", "Op_multiply", "Op_divide", "Op_mod", "Op_add", "Op_subtract",
    "Op_negate", "Op_not", "Op_less", "Op_lessequal", "Op_greater", "Op_greaterequal",
    "Op_equal", "Op_notequal", "Op_assign", "Op_and", "Op_or", "Keyword_if",
    "Keyword_else", "Keyword_while", "Keyword_print", "Keyword_putc", "LeftParen",
    "RightParen", "LeftBrace", "RightBrace", "Semicolon", "Comma", "Identifier",
    "Integer", "String"
};
const int TK_EOI = 0;
const int TK_MUL = 1;
const int TK_DIV = 2;
const int TK_MOD = 3;
const int TK_ADD = 4;
const int TK_SUB = 5;
const int TK_NOT = 7;
const int TK_LSS = 8;
const int TK_LEQ = 9;
const int TK_GTR = 10;
const int TK_GEQ = 11;
const int TK_EQ = 12;
const int TK_NEQ = 13;
const int TK_ASSIGN = 14;
const int TK_AND = 15;
const int TK_OR = 16;
const int TK_IF = 17;
const int TK_ELSE = 18;
const int TK_WHILE = 19;
const int TK_PRINT = 20;
const int TK_PUTC = 21;
const int TK_LPAREN = 22;
const int TK_RPAREN = 23;
const int TK_LBRACE = 24;
const int TK_RBRACE = 25;
const int TK_SEMI = 26;
const int TK_COMMA = 27;
const int TK_IDENT = 28;
const int TK_INTEGER = 29;
const int TK_STRING = 30;

struct Tok {
    public int tok;
    public int line;
    public int col;
    public int n;
    public string text;
}

class Lexer {
    uint8[] src;
    int pos = 0;
    int the_ch = 32; // dummy first char - but it must be a space; -1 means end of input
    int the_col = 0;
    int the_line = 1;

    public Lexer(uint8[] source) {
        src = source;
    }

    // show error and exit
    void error_exit(int line, int col, string msg) {
        stdout.printf("%d %d %s\n", line, col, msg);
        Process.exit(1);
    }

    // get the next character from the input
    int next_ch() {
        if (pos < src.length) {
            the_ch = (int) src[pos];
            pos++;
        } else {
            the_ch = -1;
        }
        the_col++;
        if (the_ch == 10) {
            the_line++;
            the_col = 0;
        }
        return the_ch;
    }

    bool is_digit(int c) {
        return c >= 48 && c <= 57;
    }

    bool is_alnum(int c) {
        return is_digit(c) || (c >= 65 && c <= 90) || (c >= 97 && c <= 122);
    }

    bool is_space(int c) {
        return c == 32 || (c >= 9 && c <= 13);
    }

    int keyword(string text) {
        switch (text) {
        case "if": return TK_IF;
        case "else": return TK_ELSE;
        case "print": return TK_PRINT;
        case "putc": return TK_PUTC;
        case "while": return TK_WHILE;
        default: return -1;
        }
    }

    int symbol(int c) {
        switch (c) {
        case '{': return TK_LBRACE;
        case '}': return TK_RBRACE;
        case '(': return TK_LPAREN;
        case ')': return TK_RPAREN;
        case '+': return TK_ADD;
        case '-': return TK_SUB;
        case '*': return TK_MUL;
        case '%': return TK_MOD;
        case ';': return TK_SEMI;
        case ',': return TK_COMMA;
        default: return -1;
        }
    }

    Tok make(int tok, int line, int col, int n = 0, string text = "") {
        return Tok() { tok = tok, line = line, col = col, n = n, text = text };
    }

    // 'x' - character constants
    Tok char_lit(int err_line, int err_col) {
        next_ch(); // skip opening quote
        int n = the_ch;
        if (the_ch == '\'') {
            error_exit(err_line, err_col, "empty character constant");
        } else if (the_ch == '\\') {
            next_ch();
            if (the_ch == 'n') {
                n = 10;
            } else if (the_ch == '\\') {
                n = 92;
            } else {
                error_exit(err_line, err_col, "unknown escape sequence \\%d".printf(the_ch));
            }
        }
        if (next_ch() != '\'') {
            error_exit(err_line, err_col, "multi-character constant");
        }
        next_ch();
        return make(TK_INTEGER, err_line, err_col, n);
    }

    // "string" (the text keeps its escapes, as the task output shows them)
    Tok string_lit(int start, int err_line, int err_col) {
        var text = new StringBuilder();
        while (next_ch() != start) {
            if (the_ch == -1) error_exit(err_line, err_col, "EOF while scanning string literal");
            if (the_ch == 10) error_exit(err_line, err_col, "EOL while scanning string literal");
            if (the_ch == '\\') {
                next_ch();
                if (the_ch != 'n' && the_ch != '\\') {
                    error_exit(err_line, err_col, "escape sequence unknown \\%d".printf(the_ch));
                }
                text.append_c('\\');
            }
            text.append_c((char) the_ch);
        }
        next_ch();
        return make(TK_STRING, err_line, err_col, 0, text.str);
    }

    // handle identifiers and integers
    Tok ident_or_int(int err_line, int err_col) {
        bool is_number = true;
        var text = new StringBuilder();
        while (is_alnum(the_ch) || the_ch == '_') {
            text.append_c((char) the_ch);
            if (!is_digit(the_ch)) is_number = false;
            next_ch();
        }
        if (text.len == 0) {
            error_exit(err_line, err_col, "ident_or_int: unrecognized character: (%d)".printf(the_ch));
        }
        if (is_digit((int) text.str[0])) {
            if (!is_number) error_exit(err_line, err_col, "invalid number: " + text.str);
            return make(TK_INTEGER, err_line, err_col, int.parse(text.str));
        }
        int k = keyword(text.str);
        if (k >= 0) return make(k, err_line, err_col);
        return make(TK_IDENT, err_line, err_col, 0, text.str);
    }

    // look ahead for '>=', etc.
    Tok follow(int expect, int ifyes, int ifno, int err_line, int err_col) {
        if (next_ch() == expect) {
            next_ch();
            return make(ifyes, err_line, err_col);
        }
        if (ifno == TK_EOI) {
            error_exit(err_line, err_col, "follow: unrecognized character: (%d)".printf(the_ch));
        }
        return make(ifno, err_line, err_col);
    }

    // return the next token
    public Tok gettok() {
        while (true) {
            while (is_space(the_ch)) next_ch();
            int err_line = the_line;
            int err_col = the_col;
            if (the_ch == -1) return make(TK_EOI, err_line, err_col);
            if (the_ch == '/') {
                if (next_ch() != '*') return make(TK_DIV, err_line, err_col);
                // comment found
                next_ch();
                bool closed = false;
                while (!closed) {
                    if (the_ch == '*') {
                        if (next_ch() == '/') {
                            next_ch();
                            closed = true;
                        }
                    } else if (the_ch == -1) {
                        error_exit(err_line, err_col, "EOF in comment");
                    } else {
                        next_ch();
                    }
                }
                continue;
            }
            if (the_ch == '\'') return char_lit(err_line, err_col);
            if (the_ch == '<') return follow('=', TK_LEQ, TK_LSS, err_line, err_col);
            if (the_ch == '>') return follow('=', TK_GEQ, TK_GTR, err_line, err_col);
            if (the_ch == '=') return follow('=', TK_EQ, TK_ASSIGN, err_line, err_col);
            if (the_ch == '!') return follow('=', TK_NEQ, TK_NOT, err_line, err_col);
            if (the_ch == '&') return follow('&', TK_AND, TK_EOI, err_line, err_col);
            if (the_ch == '|') return follow('|', TK_OR, TK_EOI, err_line, err_col);
            if (the_ch == '"') return string_lit(the_ch, err_line, err_col);
            int sym = symbol(the_ch);
            if (sym >= 0) {
                next_ch();
                return make(sym, err_line, err_col);
            }
            return ident_or_int(err_line, err_col);
        }
    }
}

void main(string[] args) {
    string name = args.length > 1 ? args[1] : "rsc/input.txt";
    uint8[] data;
    try {
        FileUtils.get_data(name, out data);
    } catch (FileError e) {
        stdout.printf("Can't open %s\n", name);
        Process.exit(1);
    }
    var lexer = new Lexer(data);
    while (true) {
        Tok t = lexer.gettok();
        var out_line = "%5d  %5d %-14s".printf(t.line, t.col, ALL_SYMS[t.tok]);
        if (t.tok == TK_INTEGER) {
            out_line += " %d".printf(t.n);
        } else if (t.tok == TK_IDENT) {
            out_line += " " + t.text;
        } else if (t.tok == TK_STRING) {
            out_line += " \"" + t.text + "\"";
        }
        stdout.printf("%s\n", out_line);
        if (t.tok == TK_EOI) break;
    }
}
