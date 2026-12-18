# Rosetta Code: Runtime evaluation/In an environment - https://rosettacode.org/wiki/Runtime_evaluation/In_an_environment
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no built-in eval, so a small evaluator parses and evaluates the expression string at run time
# (integer literals, the variable x looked up in an environment, parentheses and the power operator **).


struct Parser(Copyable, Movable):
    var s: List[UInt8]
    var pos: Int
    var env: Dict[String, Int]

    def __init__(out self, code: String, var env: Dict[String, Int]):
        self.s = List[UInt8](code.as_bytes())
        self.pos = 0
        self.env = env^

    def skip(mut self):
        while self.pos < len(self.s) and self.s[self.pos] == 32:
            self.pos += 1

    def parse_atom(mut self) raises -> Int:
        self.skip()
        if self.pos < len(self.s) and is_digit(self.s[self.pos]):
            var v = 0
            while self.pos < len(self.s) and is_digit(self.s[self.pos]):
                v = v * 10 + Int(self.s[self.pos] - 48)
                self.pos += 1
            return v
        if self.pos < len(self.s) and is_alpha(self.s[self.pos]):
            var name: List[UInt8] = []
            while self.pos < len(self.s) and (
                is_alpha(self.s[self.pos]) or is_digit(self.s[self.pos])
            ):
                name.append(self.s[self.pos])
                self.pos += 1
            var key = String(unsafe_from_utf8=name)
            if key not in self.env:
                raise Error("unbound name")
            return self.env[key]
        if self.pos < len(self.s) and self.s[self.pos] == 40:
            self.pos += 1
            var v = self.parse_power()
            self.skip()
            if self.pos >= len(self.s) or self.s[self.pos] != 41:
                raise Error("expected )")
            self.pos += 1
            return v
        raise Error("syntax error")

    # power := atom [ "**" power ]   (right associative)
    def parse_power(mut self) raises -> Int:
        var base = self.parse_atom()
        self.skip()
        if (
            self.pos + 1 < len(self.s)
            and self.s[self.pos] == 42
            and self.s[self.pos + 1] == 42
        ):
            self.pos += 2
            var e = self.parse_power()
            return base**e
        return base


def is_digit(c: UInt8) -> Bool:
    return c >= 48 and c <= 57


def is_alpha(c: UInt8) -> Bool:
    return (c >= 97 and c <= 122) or (c >= 65 and c <= 90) or c == 95


def eval_in(code: String, var env: Dict[String, Int]) raises -> Int:
    var p = Parser(code, env^)
    var v = p.parse_power()
    p.skip()
    if p.pos != len(p.s):
        raise Error("trailing input")
    return v


def eval_with_x(code: String, a: Int, b: Int) raises -> Int:
    var env_b: Dict[String, Int] = {"x": b}
    var env_a: Dict[String, Int] = {"x": a}
    var rb = eval_in(code, env_b^)
    var ra = eval_in(code, env_a^)
    return rb - ra


def main() raises:
    print(eval_with_x("2 ** x", 3, 5))
