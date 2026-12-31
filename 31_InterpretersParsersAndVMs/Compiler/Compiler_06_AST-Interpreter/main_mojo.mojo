# Rosetta Code: Compiler/AST interpreter - https://rosettacode.org/wiki/Compiler/AST_interpreter
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: nodes live in parallel lists inside one struct and refer to each other by index (-1 = none).
from std.sys import exit

comptime nd_ident = 0
comptime nd_string = 1
comptime nd_integer = 2
comptime nd_sequence = 3
comptime nd_if = 4
comptime nd_prtc = 5
comptime nd_prts = 6
comptime nd_prti = 7
comptime nd_while = 8
comptime nd_assign = 9
comptime nd_negate = 10
comptime nd_not = 11
comptime nd_mul = 12
comptime nd_div = 13
comptime nd_mod = 14
comptime nd_add = 15
comptime nd_sub = 16
comptime nd_lss = 17
comptime nd_leq = 18
comptime nd_gtr = 19
comptime nd_geq = 20
comptime nd_eql = 21
comptime nd_neq = 22
comptime nd_and = 23
comptime nd_or = 24


def node_names() -> Dict[String, Int]:
    return {
        "Identifier": nd_ident, "String": nd_string, "Integer": nd_integer,
        "Sequence": nd_sequence, "If": nd_if, "Prtc": nd_prtc, "Prts": nd_prts,
        "Prti": nd_prti, "While": nd_while, "Assign": nd_assign,
        "Negate": nd_negate, "Not": nd_not, "Multiply": nd_mul, "Divide": nd_div,
        "Mod": nd_mod, "Add": nd_add, "Subtract": nd_sub, "Less": nd_lss,
        "LessEqual": nd_leq, "Greater": nd_gtr, "GreaterEqual": nd_geq,
        "Equal": nd_eql, "NotEqual": nd_neq, "And": nd_and, "Or": nd_or,
    }


def error(msg: String):
    print("error: " + msg)
    exit(1)


def c_div(a: Int, b: Int) -> Int:
    var q = abs(a) // abs(b)
    if (a < 0) == (b < 0):
        return q
    return -q


def c_mod(a: Int, b: Int) -> Int:
    return a - b * c_div(a, b)


def b2i(b: Bool) -> Int:
    if b:
        return 1
    return 0


struct Interp(Movable):
    var lines: List[String]
    var pos: Int
    var kinds: Dict[String, Int]
    var n_type: List[Int]
    var n_left: List[Int]
    var n_right: List[Int]
    var n_value: List[Int]
    var string_pool: List[String]
    var global_names: List[String]
    var global_values: List[Int]
    var out: String

    def __init__(out self, var lines: List[String]):
        self.lines = lines^
        self.pos = 0
        self.kinds = node_names()
        self.n_type = List[Int]()
        self.n_left = List[Int]()
        self.n_right = List[Int]()
        self.n_value = List[Int]()
        self.string_pool = List[String]()
        self.global_names = List[String]()
        self.global_values = List[Int]()
        self.out = ""

    def make_node(mut self, node_type: Int, left: Int, right: Int, value: Int) -> Int:
        self.n_type.append(node_type)
        self.n_left.append(left)
        self.n_right.append(right)
        self.n_value.append(value)
        return len(self.n_type) - 1

    def fetch_string_offset(mut self, st: String) -> Int:
        var inner = String(st[byte=1 : st.byte_length() - 1])
        var s = inner.replace("\\n", "\n").replace("\\\\", "\\")
        for i in range(len(self.string_pool)):
            if self.string_pool[i] == s:
                return i
        self.string_pool.append(s)
        return len(self.string_pool) - 1

    def fetch_var_offset(mut self, name: String) -> Int:
        for i in range(len(self.global_names)):
            if self.global_names[i] == name:
                return i
        self.global_names.append(name)
        self.global_values.append(0)
        return len(self.global_names) - 1

    def load_ast(mut self) raises -> Int:
        if self.pos >= len(self.lines):
            error("unexpected end of input")
        var line = String(self.lines[self.pos].rstrip())
        self.pos += 1
        if line.byte_length() == 0:
            error("empty line")
        if line.startswith(";"):
            return -1
        var stripped = String(line.strip())
        var sp = stripped.find(" ")
        var tok = stripped
        var p = String("")
        if sp >= 0:
            tok = String(stripped[byte=0:sp])
            var tail = String(stripped[byte = sp + 1 :])
            p = String(tail.strip())
        var found = self.kinds.get(tok)
        if not found:
            error("Unknown token " + tok)
            return -1
        var node_type = found.value()
        if p.byte_length() > 0:
            var n = 0
            if node_type == nd_ident:
                n = self.fetch_var_offset(p)
            elif node_type == nd_integer:
                n = atol(p)
            elif node_type == nd_string:
                n = self.fetch_string_offset(p)
            else:
                error("Unknown node type: " + p)
            return self.make_node(node_type, -1, -1, n)
        var left = self.load_ast()
        var right = self.load_ast()
        return self.make_node(node_type, left, right, 0)

    def interp(mut self, x: Int) -> Int:
        if x == -1:
            return 0
        var t = self.n_type[x]
        var l = self.n_left[x]
        var r = self.n_right[x]
        if t == nd_integer or t == nd_string:
            return self.n_value[x]
        elif t == nd_ident:
            return self.global_values[self.n_value[x]]
        elif t == nd_assign:
            var v = self.interp(r)
            self.global_values[self.n_value[l]] = v
            return v
        elif t == nd_add:
            var a = self.interp(l)
            var b = self.interp(r)
            return a + b
        elif t == nd_sub:
            var a = self.interp(l)
            var b = self.interp(r)
            return a - b
        elif t == nd_mul:
            var a = self.interp(l)
            var b = self.interp(r)
            return a * b
        elif t == nd_div:
            var a = self.interp(l)
            var b = self.interp(r)
            return c_div(a, b)
        elif t == nd_mod:
            var a = self.interp(l)
            var b = self.interp(r)
            return c_mod(a, b)
        elif t == nd_lss:
            var a = self.interp(l)
            var b = self.interp(r)
            return b2i(a < b)
        elif t == nd_gtr:
            var a = self.interp(l)
            var b = self.interp(r)
            return b2i(a > b)
        elif t == nd_leq:
            var a = self.interp(l)
            var b = self.interp(r)
            return b2i(a <= b)
        elif t == nd_geq:
            var a = self.interp(l)
            var b = self.interp(r)
            return b2i(a >= b)
        elif t == nd_eql:
            var a = self.interp(l)
            var b = self.interp(r)
            return b2i(a == b)
        elif t == nd_neq:
            var a = self.interp(l)
            var b = self.interp(r)
            return b2i(a != b)
        elif t == nd_and:
            var a = self.interp(l)
            if a == 0:
                return a
            return self.interp(r)
        elif t == nd_or:
            var a = self.interp(l)
            if a != 0:
                return a
            return self.interp(r)
        elif t == nd_negate:
            var a = self.interp(l)
            return -a
        elif t == nd_not:
            var a = self.interp(l)
            return b2i(a == 0)
        elif t == nd_if:
            var c = self.interp(l)
            if c != 0:
                _ = self.interp(self.n_left[r])
            else:
                _ = self.interp(self.n_right[r])
            return 0
        elif t == nd_while:
            while self.interp(l) != 0:
                _ = self.interp(r)
            return 0
        elif t == nd_prtc:
            var a = self.interp(l)
            self.out += chr(a)
            return 0
        elif t == nd_prti:
            var a = self.interp(l)
            self.out += String(a)
            return 0
        elif t == nd_prts:
            var a = self.interp(l)
            self.out += self.string_pool[a]
            return 0
        elif t == nd_sequence:
            _ = self.interp(l)
            _ = self.interp(r)
            return 0
        else:
            error("interp: unknown tree type " + String(t))
            return 0


def main() raises:
    var text: String
    with open("rsc/input.txt", "r") as f:
        text = f.read()
    var lines = List[String]()
    for piece in text.split("\n"):
        lines.append(String(piece))
    var ip = Interp(lines^)
    var x = ip.load_ast()
    _ = ip.interp(x)
    print(ip.out, end="")
