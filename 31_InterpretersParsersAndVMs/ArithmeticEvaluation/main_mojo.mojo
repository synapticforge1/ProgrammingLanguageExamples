# Rosetta Code: Arithmetic evaluation - https://rosettacode.org/wiki/Arithmetic_evaluation
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Differences from main_py.py: Mojo has no classes with dynamic dispatch, so the AST is parallel lists linked by
# index (-1 = none) inside a struct; the two Python state dicts become a Bool; '/' is true division (Float64),
# and a result prints as an integer when no division was involved, as Python does.


struct Ast(Copyable, Movable):
    var op: List[Int]  # operator character code, 0 for a leaf
    var left: List[Int]
    var right: List[Int]
    var value: List[Int]

    def __init__(out self):
        self.op = []
        self.left = []
        self.right = []
        self.value = []

    def add(mut self, op: Int, left: Int, right: Int, value: Int) -> Int:
        self.op.append(op)
        self.left.append(left)
        self.right.append(right)
        self.value.append(value)
        return len(self.op) - 1

    # Returns (value, is_float); '/' always gives a float like Python's truediv.
    def eval(self, n: Int) -> Tuple[Float64, Bool]:
        if self.op[n] == 0:
            return (Float64(self.value[n]), False)
        var a = self.eval(self.left[n])
        var b = self.eval(self.right[n])
        var o = self.op[n]
        var is_float = a[1] or b[1]
        if o == ord("+"):
            return (a[0] + b[0], is_float)
        if o == ord("-"):
            return (a[0] - b[0], is_float)
        if o == ord("*"):
            return (a[0] * b[0], is_float)
        if o == ord("/"):
            return (a[0] / b[0], True)
        return (a[0] ** b[0], is_float)


def precedence(c: Int) -> Tuple[Int, Int]:
    # (left, right) precedence as in the Python opDict; '^' is right associative
    if c == ord("+") or c == ord("-"):
        return (2, 2)
    if c == ord("*") or c == ord("/"):
        return (3, 3)
    if c == ord("^"):
        return (4, 5)
    return (0, 8)  # '('


struct Yaccer(Copyable, Movable):
    var ast: Ast
    var opers: List[Int]
    var nodes: List[Int]
    var expect_value: Bool  # state1 = True, state2 = False

    def __init__(out self):
        self.ast = Ast()
        self.opers = []
        self.nodes = []
        self.expect_value = True

    def value(mut self, text: String) raises:
        if not self.expect_value:
            print('parse error - near operator "' + text + '"')
            return
        var n = self.ast.add(0, -1, -1, atol(text))
        self.nodes.append(n)
        self.expect_value = False

    def reduce(mut self, prec: Int):
        while len(self.opers) > 0:
            var tail = self.opers[len(self.opers) - 1]
            if precedence(tail)[0] < prec:
                break
            _ = self.opers.pop()
            var r = self.nodes.pop()
            var l = self.nodes.pop()
            var n = self.ast.add(tail, l, r, 0)
            self.nodes.append(n)

    def operator(mut self, c: Int):
        # operator or open paren
        var open_paren = c == ord("(")
        if open_paren == (not self.expect_value):
            print('parse error - near operator "' + chr(c) + '"')
            return
        self.reduce(precedence(c)[1])
        self.opers.append(c)
        self.expect_value = True

    def close_paren(mut self):
        if self.expect_value:
            print('parse error - near operator ")"')
            return
        self.reduce(1)
        if len(self.opers) > 0:
            _ = self.opers.pop()  # pop off open parenthesis
        else:
            print("Error - no open parenthesis matches close parens.")
        self.expect_value = False

    def end(mut self) -> Int:
        self.reduce(0)
        return self.nodes.pop()


def lex(expr: String, mut p: Yaccer) raises -> Int:
    var bgn = -1
    var cp = -1
    var bytes = expr.as_bytes()
    for c in bytes:
        cp += 1
        var ch = Int(c)
        if chr(ch) in "+-/*^()":
            if bgn >= 0:
                p.value(String(expr[byte=bgn:cp]))
                bgn = -1
            if chr(ch) == "(":
                p.operator(ch)
            elif chr(ch) == ")":
                p.close_paren()
            else:
                p.operator(ch)
        elif chr(ch) == " " or chr(ch) == "\t":
            if bgn >= 0:
                p.value(String(expr[byte=bgn:cp]))
                bgn = -1
        elif ch >= ord("0") and ch <= ord("9"):
            if bgn < 0:
                bgn = cp
        else:
            print("Invalid character in expression")
            if bgn >= 0:
                p.value(String(expr[byte=bgn:cp]))
                bgn = -1
    if bgn >= 0:
        p.value(String(expr[byte=bgn : cp + 1]))
    return p.end()


def main() raises:
    var expr = "(1+3)*7"
    var p = Yaccer()
    var root = lex(expr, p)
    var res = p.ast.eval(root)
    if res[1]:
        print(expr, "=", res[0])
    else:
        print(expr, "=", Int(res[0]))
