# Rosetta Code: Compiler/Verifying syntax - https://rosettacode.org/wiki/Compiler/Verifying_syntax
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Changed from main_py.py: Mojo has no regex library, so the (or|and|not)\b and \d+ / [a-zA-Z0-9_]+ matches are
# hand-written byte tests; the parser state (source bytes and position) lives in a struct instead of globals.

from std.sys import argv


def is_digit(c: UInt8) -> Bool:
    return c >= 48 and c <= 57


def is_alpha(c: UInt8) -> Bool:
    return (c >= 65 and c <= 90) or (c >= 97 and c <= 122)


def is_word(c: UInt8) -> Bool:
    return is_digit(c) or is_alpha(c) or c == 95


struct Parser(Movable):
    var source: String
    var src: List[UInt8]
    var pos: Int

    def __init__(out self, source: String):
        self.source = source
        self.src = List[UInt8]()
        for b in source.as_bytes():
            self.src.append(b)
        self.pos = 0

    def error(self, message: String) raises:
        print("false  " + self.source)
        print(" " * (self.pos + 7) + "^ " + message)
        raise Error(message)

    def skip_ws(mut self):
        while self.pos < len(self.src) and (
            self.src[self.pos] == 32
            or (self.src[self.pos] >= 9 and self.src[self.pos] <= 13)
        ):
            self.pos += 1

    def at(self, c: String) -> Bool:
        return self.pos < len(self.src) and self.src[self.pos] == c.as_bytes()[0]

    def starts(self, word: String) -> Bool:
        var w = word.as_bytes()
        if self.pos + len(w) > len(self.src):
            return False
        for i in range(len(w)):
            if self.src[self.pos + i] != w[i]:
                return False
        return True

    def is_operator_word(self) -> Bool:
        # regex (or|and|not)\b at pos
        for w in ["or", "and", "not"]:
            if self.starts(String(w)):
                var e = self.pos + w.byte_length()
                if e >= len(self.src) or not is_word(self.src[e]):
                    return True
        return False

    def expr(mut self, level: Int) raises:
        self.skip_ws()

        if self.at("("):
            self.pos += 1
            self.expr(0)
            if not self.at(")"):
                self.error("missing close paren")
            self.pos += 1
        elif level <= 4 and self.starts("not "):
            self.pos += 4
            self.expr(6)
        elif self.is_operator_word():
            self.error("expected a primary, found an operator")
        elif self.pos < len(self.src) and is_digit(self.src[self.pos]):
            while self.pos < len(self.src) and is_digit(self.src[self.pos]):
                self.pos += 1
        elif self.pos < len(self.src) and is_alpha(self.src[self.pos]):
            while self.pos < len(self.src) and is_word(self.src[self.pos]):
                self.pos += 1
        else:
            self.error("expected a primary")

        while True:
            self.skip_ws()
            if level <= 2 and self.starts("or "):
                self.pos += 3
                self.expr(3)
            elif level <= 3 and self.starts("and "):
                self.pos += 4
                self.expr(4)
            elif level <= 4 and (self.at("=") or self.at("<")):
                self.pos += 1
                self.expr(5)
            elif level == 5 and (self.at("=") or self.at("<")):
                self.error("non-associative")
            elif level <= 6 and (self.at("+") or self.at("-")):
                self.pos += 1
                self.expr(7)
            elif level <= 7 and (self.at("*") or self.at("/")):
                self.pos += 1
                self.expr(8)
            else:
                break


def parse(source: String) raises:
    var p = Parser(source)
    try:
        p.expr(0)
        if p.pos < len(p.src):
            p.error("unexpected character following valid parse")
        print(" true  " + source)
    except:
        pass


def main() raises:
    var args = argv()
    var path = String("rsc/input.txt")
    if len(args) > 1:
        path = String(args[1])
    var text: String
    with open(path, "r") as f:
        text = f.read()
    for line in text.split("\n"):
        var s = String(line)
        if s.endswith("\r"):
            var t = String(s[byte=0 : s.byte_length() - 1])
            s = t^
        if s.byte_length() > 0:
            parse(s)
