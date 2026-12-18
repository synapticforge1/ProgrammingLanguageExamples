# Rosetta Code: Truth table - https://rosettacode.org/wiki/Truth_table
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Differs from main_py.py (D73): Mojo has no eval, so a small recursive-descent parser evaluates the expression
# (names, parentheses and the operators | ^ & with Python's precedence, on 0/1 values).
# Standard input is read whole with the file-descriptor reader and split into lines, because input() loses the lines after the first
# when stdin is redirected.
from std.sys import stdin


def is_name_char(c: UInt8) -> Bool:
    return (
        (c >= 65 and c <= 90) or (c >= 97 and c <= 122) or c == 95 or (c >= 48 and c <= 57)
    )


def tokenize(text: String) -> List[String]:
    var tokens: List[String] = []
    var cur = String("")
    for c in text.as_bytes():
        if is_name_char(c):
            cur += chr(Int(c))
            continue
        if len(cur.as_bytes()) > 0:
            tokens.append(cur)
            cur = String("")
        if c != 32 and c != 9:
            tokens.append(chr(Int(c)))
    if len(cur.as_bytes()) > 0:
        tokens.append(cur)
    return tokens^


def is_name(tok: String) -> Bool:
    var b = tok.as_bytes()
    return len(b) > 0 and is_name_char(b[0])


struct Parser(Copyable, Movable):
    var tokens: List[String]
    var names: List[String]
    var values: List[Int]
    var pos: Int

    def __init__(out self, tokens: List[String], names: List[String], values: List[Int]):
        self.tokens = tokens.copy()
        self.names = names.copy()
        self.values = values.copy()
        self.pos = 0

    def peek(self) -> String:
        if self.pos < len(self.tokens):
            return self.tokens[self.pos]
        return String("")

    def parse_or(mut self) raises -> Int:
        var v = self.parse_xor()
        while self.peek() == "|":
            self.pos += 1
            var r = self.parse_xor()
            v = v | r
        return v

    def parse_xor(mut self) raises -> Int:
        var v = self.parse_and()
        while self.peek() == "^":
            self.pos += 1
            var r = self.parse_and()
            v = v ^ r
        return v

    def parse_and(mut self) raises -> Int:
        var v = self.parse_atom()
        while self.peek() == "&":
            self.pos += 1
            var r = self.parse_atom()
            v = v & r
        return v

    def parse_atom(mut self) raises -> Int:
        var tok = self.peek()
        self.pos += 1
        if tok == "(":
            var v = self.parse_or()
            if self.peek() != ")":
                raise Error("expected )")
            self.pos += 1
            return v
        if is_name(tok):
            for i in range(len(self.names)):
                if self.names[i] == tok:
                    return self.values[i]
        raise Error("syntax error near " + repr(tok))


def evaluate(tokens: List[String], names: List[String], values: List[Int]) raises -> Int:
    var p = Parser(tokens, names, values)
    var v = p.parse_or()
    if p.pos != len(tokens):
        raise Error("syntax error")
    return v


def read_all_stdin() raises -> String:
    var data: List[UInt8] = []
    var buf = List[UInt8](length=4096, fill=0)
    var fd = stdin
    while True:
        var n = fd.read_bytes(Span(buf))
        if n <= 0:
            break
        for i in range(n):
            data.append(buf[i])
    return String(unsafe_from_utf8=data)

def main() raises:
    # input() in Mojo 1.2 drops the rest of a redirected stdin after the first line, so read all of stdin and
    # hand out its lines one by one, like Python's input().
    var lines = read_all_stdin().split("\n")
    var line_count = len(lines)
    if line_count > 0 and len(lines[line_count - 1].as_bytes()) == 0:
        line_count -= 1
    var next_line = 0
    while True:
        print("\nBoolean expression: ", end="")
        if next_line >= line_count:
            print("\nThank you")
            break
        var raw = String(lines[next_line])
        next_line += 1
        var bexp = String(raw.strip())
        if len(bexp.as_bytes()) == 0:
            print("\nThank you")
            break
        var tokens = tokenize(bexp)
        var names: List[String] = []
        for t in tokens:
            if is_name(t):
                var seen = False
                for n in names:
                    if n == t:
                        seen = True
                if not seen:
                    names.append(t)
        print("\n" + " ".join(names), ":", bexp)
        var n = len(names)
        for k in range(1 << n):
            var values: List[Int] = []
            for i in range(n):
                values.append((k >> (n - 1 - i)) & 1)
            print(" ".join(values), ":", evaluate(tokens, names, values))
