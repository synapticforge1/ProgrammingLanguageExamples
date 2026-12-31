# Rosetta Code: Compiler/Lexical analyzer - https://rosettacode.org/wiki/Compiler/lexical_analyzer
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Changes from main_py.py: the scanner is a struct with methods (a nested def cannot call itself, so the comment skip is a loop in gettok); the source is scanned as bytes (the test input is ASCII).
from std.sys import argv, exit

comptime tk_eoi = 0
comptime tk_integer = 29
comptime tk_ident = 28
comptime tk_string = 30


def all_syms() -> List[String]:
    return [
        "End_of_input", "Op_multiply", "Op_divide", "Op_mod", "Op_add", "Op_subtract",
        "Op_negate", "Op_not", "Op_less", "Op_lessequal", "Op_greater", "Op_greaterequal",
        "Op_equal", "Op_notequal", "Op_assign", "Op_and", "Op_or", "Keyword_if",
        "Keyword_else", "Keyword_while", "Keyword_print", "Keyword_putc", "LeftParen",
        "RightParen", "LeftBrace", "RightBrace", "Semicolon", "Comma", "Identifier",
        "Integer", "String",
    ]


def symbols() -> Dict[String, Int]:
    # single character only symbols: token index in all_syms
    return {"{": 24, "}": 25, "(": 22, ")": 23, "+": 4, "-": 5, "*": 1, "%": 3, ";": 26, ",": 27}


def key_words() -> Dict[String, Int]:
    return {"if": 17, "else": 18, "print": 20, "putc": 21, "while": 19}


def is_space(c: Int) -> Bool:
    return c == 32 or (c >= 9 and c <= 13)


def is_digit(c: Int) -> Bool:
    return c >= 48 and c <= 57


def is_alnum(c: Int) -> Bool:
    return is_digit(c) or (c >= 65 and c <= 90) or (c >= 97 and c <= 122)


def error(line: Int, col: Int, msg: String):
    print(line, col, msg)
    exit(1)


struct Tok(Copyable, Movable):
    var kind: Int
    var line: Int
    var col: Int
    var num: Int
    var text: String

    def __init__(out self, kind: Int, line: Int, col: Int):
        self.kind = kind
        self.line = line
        self.col = col
        self.num = 0
        self.text = ""


struct Lexer(Movable):
    var src: List[UInt8]
    var pos: Int
    var ch: Int  # -1 at end of input
    var col: Int
    var line: Int

    def __init__(out self, var src: List[UInt8]):
        self.src = src^
        self.pos = 0
        self.ch = 32  # dummy first char, it must be a space
        self.col = 0
        self.line = 1

    def next_ch(mut self) -> Int:
        if self.pos < len(self.src):
            self.ch = Int(self.src[self.pos])
            self.pos += 1
        else:
            self.ch = -1
        self.col += 1
        if self.ch == 10:
            self.line += 1
            self.col = 0
        return self.ch

    def char_lit(mut self, err_line: Int, err_col: Int) -> Tok:
        var n = self.next_ch()  # skip opening quote
        if self.ch == 39:
            error(err_line, err_col, "empty character constant")
        elif self.ch == 92:
            _ = self.next_ch()
            if self.ch == 110:
                n = 10
            elif self.ch == 92:
                n = 92
            else:
                error(err_line, err_col, "unknown escape sequence \\" + String(chr(self.ch)))
        if self.next_ch() != 39:
            error(err_line, err_col, "multi-character constant")
        _ = self.next_ch()
        var t = Tok(tk_integer, err_line, err_col)
        t.num = n
        return t^

    def string_lit(mut self, start: Int, err_line: Int, err_col: Int) -> Tok:
        var text = String("")
        while self.next_ch() != start:
            if self.ch == -1:
                error(err_line, err_col, "EOF while scanning string literal")
            if self.ch == 10:
                error(err_line, err_col, "EOL while scanning string literal")
            if self.ch == 92:
                _ = self.next_ch()
                if self.ch != 110:
                    error(err_line, err_col, "escape sequence unknown \\" + String(chr(self.ch)))
                self.ch = 10
            text += String(chr(self.ch))
        _ = self.next_ch()
        var t = Tok(tk_string, err_line, err_col)
        t.text = text
        return t^

    def ident_or_int(mut self, err_line: Int, err_col: Int) raises -> Tok:
        var is_number = True
        var text = String("")
        while self.ch != -1 and (is_alnum(self.ch) or self.ch == 95):
            text += String(chr(self.ch))
            if not is_digit(self.ch):
                is_number = False
            _ = self.next_ch()

        if text.byte_length() == 0:
            error(err_line, err_col, "ident_or_int: unrecognized character: (" + String(self.ch) + ") '" + String(chr(self.ch)) + "'")

        if is_digit(Int(text.as_bytes()[0])):
            if not is_number:
                error(err_line, err_col, "invalid number: " + text)
            var t = Tok(tk_integer, err_line, err_col)
            t.num = atol(text)
            return t^

        var kw = key_words()
        if text in kw:
            return Tok(kw[text], err_line, err_col)

        var t = Tok(tk_ident, err_line, err_col)
        t.text = text
        return t^

    def follow(mut self, expect: Int, ifyes: Int, ifno: Int, err_line: Int, err_col: Int) -> Tok:
        if self.next_ch() == expect:
            _ = self.next_ch()
            return Tok(ifyes, err_line, err_col)
        if ifno == tk_eoi:
            error(err_line, err_col, "follow: unrecognized character: (" + String(self.ch) + ") '" + String(chr(self.ch)) + "'")
        return Tok(ifno, err_line, err_col)

    def gettok(mut self) raises -> Tok:
        var syms = symbols()
        while True:
            while self.ch != -1 and is_space(self.ch):
                _ = self.next_ch()

            var err_line = self.line
            var err_col = self.col
            var c = self.ch

            if c == -1:
                return Tok(tk_eoi, err_line, err_col)
            elif c == 47:  # '/': divide or comment
                if self.next_ch() != 42:
                    return Tok(2, err_line, err_col)
                _ = self.next_ch()
                var done = False
                while not done:
                    if self.ch == 42:
                        if self.next_ch() == 47:
                            _ = self.next_ch()
                            done = True
                    elif self.ch == -1:
                        error(err_line, err_col, "EOF in comment")
                    else:
                        _ = self.next_ch()
                continue  # comment skipped: scan the next token
            elif c == 39:
                return self.char_lit(err_line, err_col)
            elif c == 60:
                return self.follow(61, 9, 8, err_line, err_col)
            elif c == 62:
                return self.follow(61, 11, 10, err_line, err_col)
            elif c == 61:
                return self.follow(61, 12, 14, err_line, err_col)
            elif c == 33:
                return self.follow(61, 13, 7, err_line, err_col)
            elif c == 38:
                return self.follow(38, 15, tk_eoi, err_line, err_col)
            elif c == 124:
                return self.follow(124, 16, tk_eoi, err_line, err_col)
            elif c == 34:
                return self.string_lit(c, err_line, err_col)
            elif String(chr(c)) in syms:
                var sym = syms[String(chr(c))]
                _ = self.next_ch()
                return Tok(sym, err_line, err_col)
            else:
                return self.ident_or_int(err_line, err_col)


def pad(s: String, width: Int) -> String:
    var r = s
    while r.byte_length() < width:
        r += " "
    return r


def lpad(n: Int, width: Int) -> String:
    var r = String(n)
    while r.byte_length() < width:
        r = " " + r
    return r


def main() raises:
    var path = String("rsc/input.txt")
    if len(argv()) > 1:
        path = String(argv()[1])
    var text: String
    try:
        with open(path, "r") as f:
            text = f.read()
    except:
        error(0, 0, "Can't open " + path)
        return

    var lx = Lexer(List[UInt8](text.as_bytes()))
    var names = all_syms()
    while True:
        var t = lx.gettok()
        var out = lpad(t.line, 5) + "  " + lpad(t.col, 5) + " " + pad(names[t.kind], 14)
        if t.kind == tk_integer:
            out += " " + String(t.num)
        elif t.kind == tk_ident:
            out += " " + t.text
        elif t.kind == tk_string:
            out += ' "' + t.text.replace("\n", "\\n") + '"'
        print(out)
        if t.kind == tk_eoi:
            break
