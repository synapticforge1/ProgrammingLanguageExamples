# Rosetta Code: Runtime evaluation - https://rosettacode.org/wiki/Runtime_evaluation
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no built-in eval, so the string "abs(a * b)" is parsed and evaluated at run time by a small evaluator (D55, D73).


struct Evaluator(Copyable, Movable):
    var s: List[UInt8]
    var pos: Int
    var a: Int
    var b: Int

    def __init__(out self, src: String, a: Int, b: Int):
        self.s = List[UInt8](src.as_bytes())
        self.pos = 0
        self.a = a
        self.b = b

    def peek(mut self) -> Int:
        while self.pos < len(self.s) and self.s[self.pos] == 32:
            self.pos += 1
        if self.pos < len(self.s):
            return Int(self.s[self.pos])
        return 0

    def unary(mut self) raises -> Int:
        var c = self.peek()
        if c == 45:  # '-'
            self.pos += 1
            return -self.unary()
        if c >= 48 and c <= 57:
            var n = 0
            while self.pos < len(self.s) and Int(self.s[self.pos]) >= 48 and Int(self.s[self.pos]) <= 57:
                n = n * 10 + Int(self.s[self.pos]) - 48
                self.pos += 1
            return n
        if c >= 97 and c <= 122:
            var start = self.pos
            while self.pos < len(self.s) and Int(self.s[self.pos]) >= 97 and Int(self.s[self.pos]) <= 122:
                self.pos += 1
            var name = String(unsafe_from_utf8=self.s[start : self.pos])
            if name == "abs":
                if self.peek() != 40:
                    raise Error("expected (")
                self.pos += 1
                var v = self.expr()
                if self.peek() != 41:
                    raise Error("expected )")
                self.pos += 1
                return abs(v)
            if name == "a":
                return self.a
            if name == "b":
                return self.b
            raise Error("unknown name " + name)
        raise Error("unexpected character")

    def expr(mut self) raises -> Int:
        var v = self.unary()
        while self.peek() == 42:  # '*'
            self.pos += 1
            v *= self.unary()
        return v


def eval_expr(src: String, a: Int, b: Int) raises -> Int:
    var e = Evaluator(src, a, b)
    var v = e.expr()
    if e.peek() != 0:
        raise Error("trailing input")
    return v


def main() raises:
    var a = -5
    var b = 7
    print(eval_expr("abs(a * b)", a, b))
