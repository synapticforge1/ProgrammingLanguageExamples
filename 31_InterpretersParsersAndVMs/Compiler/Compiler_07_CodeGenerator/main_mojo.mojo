# Rosetta Code: Compiler/code generator - https://rosettacode.org/wiki/Compiler/code_generator
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: the AST nodes are parallel lists inside one struct (no classes with references); the
# code buffer is a List[Int] of bytes with 4-byte little-endian words, like the Python bytearray.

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

comptime op_fetch = 0
comptime op_store = 1
comptime op_push = 2
comptime op_jmp = 18
comptime op_jz = 19
comptime op_prtc = 20
comptime op_prts = 21
comptime op_prti = 22
comptime op_halt = 23
comptime word_size = 4


def node_types() -> Dict[String, Int]:
    return {
        "Identifier": 0, "String": 1, "Integer": 2, "Sequence": 3, "If": 4,
        "Prtc": 5, "Prts": 6, "Prti": 7, "While": 8, "Assign": 9,
        "Negate": 10, "Not": 11, "Multiply": 12, "Divide": 13, "Mod": 14,
        "Add": 15, "Subtract": 16, "Less": 17, "LessEqual": 18, "Greater": 19,
        "GreaterEqual": 20, "Equal": 21, "NotEqual": 22, "And": 23, "Or": 24,
    }


# node type -> opcode (binary operators)
def binary_ops() -> Dict[Int, Int]:
    return {
        17: 8, 19: 9, 18: 10, 20: 11, 21: 12, 22: 13, 23: 14, 24: 15,
        16: 4, 15: 3, 13: 7, 12: 6, 14: 5,
    }


# node type -> opcode (unary operators)
def unary_ops() -> Dict[Int, Int]:
    return {10: 16, 11: 17}


def opcode_names() -> List[String]:
    return [
        "fetch", "store", "push", "add", "sub", "mul", "div", "mod", "lt", "gt",
        "le", "ge", "eq", "ne", "and", "or", "neg", "not", "jmp", "jz",
        "prtc", "prts", "prti", "halt",
    ]


def pad_left(n: Int, width: Int) -> String:
    var s = String(n)
    while s.byte_length() < width:
        s = " " + s
    return s


struct Gen(Copyable, Movable):
    # AST nodes, linked by index (-1 = none)
    var ntype: List[Int]
    var nleft: List[Int]
    var nright: List[Int]
    var nint: List[Int]
    var nstr: List[String]
    var code: List[Int]
    var string_pool: List[String]
    var globals: List[String]

    def __init__(out self):
        self.ntype = []
        self.nleft = []
        self.nright = []
        self.nint = []
        self.nstr = []
        self.code = []
        self.string_pool = []
        self.globals = []

    def add_node(mut self, t: Int, l: Int, r: Int, iv: Int, sv: String) -> Int:
        self.ntype.append(t)
        self.nleft.append(l)
        self.nright.append(r)
        self.nint.append(iv)
        self.nstr.append(sv)
        return len(self.ntype) - 1

    def emit_byte(mut self, x: Int):
        self.code.append(x)

    def emit_word(mut self, x: Int):
        var u = x & 0xFFFFFFFF
        for _ in range(word_size):
            self.code.append(u & 0xFF)
            u = u >> 8

    def emit_word_at(mut self, at: Int, n: Int):
        var u = n & 0xFFFFFFFF
        for i in range(word_size):
            self.code[at + i] = u & 0xFF
            u = u >> 8

    def hole(mut self) -> Int:
        var t = len(self.code)
        self.emit_word(0)
        return t

    def word_at(self, at: Int) -> Int:
        var u = 0
        for i in range(word_size):
            u = u | (self.code[at + i] << (8 * i))
        if u >= 0x80000000:
            u -= 0x100000000
        return u

    def fetch_var_offset(mut self, name: String) -> Int:
        for i in range(len(self.globals)):
            if self.globals[i] == name:
                return i
        self.globals.append(name)
        return len(self.globals) - 1

    def fetch_string_offset(mut self, s: String) -> Int:
        for i in range(len(self.string_pool)):
            if self.string_pool[i] == s:
                return i
        self.string_pool.append(s)
        return len(self.string_pool) - 1

    def code_gen(mut self, x: Int) raises:
        if x < 0:
            return
        var t = self.ntype[x]
        var left = self.nleft[x]
        var right = self.nright[x]
        var bin = binary_ops()
        var un = unary_ops()
        if t == nd_ident:
            self.emit_byte(op_fetch)
            var nm = self.nstr[x]
            var n = self.fetch_var_offset(nm)
            self.emit_word(n)
        elif t == nd_integer:
            self.emit_byte(op_push)
            self.emit_word(self.nint[x])
        elif t == nd_string:
            self.emit_byte(op_push)
            var sv = self.nstr[x]
            var n = self.fetch_string_offset(sv)
            self.emit_word(n)
        elif t == nd_assign:
            var nm = self.nstr[left]
            var n = self.fetch_var_offset(nm)
            self.code_gen(right)
            self.emit_byte(op_store)
            self.emit_word(n)
        elif t == nd_if:
            self.code_gen(left)  # expr
            self.emit_byte(op_jz)  # if false, jump
            var p1 = self.hole()  # make room for jump dest
            self.code_gen(self.nleft[right])  # if true statements
            var p2 = 0
            var has_else = self.nright[right] >= 0
            if has_else:
                self.emit_byte(op_jmp)  # jump over else statements
                p2 = self.hole()
            self.emit_word_at(p1, len(self.code) - p1)
            if has_else:
                self.code_gen(self.nright[right])  # else statements
                self.emit_word_at(p2, len(self.code) - p2)
        elif t == nd_while:
            var p1 = len(self.code)
            self.code_gen(left)
            self.emit_byte(op_jz)
            var p2 = self.hole()
            self.code_gen(right)
            self.emit_byte(op_jmp)  # jump back to the top
            self.emit_word(p1 - len(self.code))
            self.emit_word_at(p2, len(self.code) - p2)
        elif t == nd_sequence:
            self.code_gen(left)
            self.code_gen(right)
        elif t == nd_prtc:
            self.code_gen(left)
            self.emit_byte(op_prtc)
        elif t == nd_prti:
            self.code_gen(left)
            self.emit_byte(op_prti)
        elif t == nd_prts:
            self.code_gen(left)
            self.emit_byte(op_prts)
        elif t in bin:
            self.code_gen(left)
            self.code_gen(right)
            self.emit_byte(bin[t])
        elif t in un:
            self.code_gen(left)
            self.emit_byte(un[t])
        else:
            print("error in code generator - found", t, ", expecting operator")
            raise Error("code generator error")

    def code_finish(mut self):
        self.emit_byte(op_halt)

    def list_code(self) raises:
        print("Datasize:", len(self.globals), "Strings:", len(self.string_pool))
        for s in self.string_pool:
            print(s)
        var names = opcode_names()
        var pc = 0
        while pc < len(self.code):
            var line = pad_left(pc, 4) + " "
            var op = self.code[pc]
            pc += 1
            if op == op_fetch:
                line += "fetch [" + String(self.word_at(pc)) + "]"
                pc += word_size
            elif op == op_store:
                line += "store [" + String(self.word_at(pc)) + "]"
                pc += word_size
            elif op == op_push:
                line += "push  " + String(self.word_at(pc))
                pc += word_size
            elif op == op_jmp or op == op_jz:
                var x = self.word_at(pc)
                line += names[op] + (
                    "    (" if op == op_jmp else "     ("
                ) + String(x) + ") " + String(pc + x)
                pc += word_size
            elif op >= 0 and op < len(names):
                line += names[op]
            else:
                print("list_code: Unknown opcode", op)
                raise Error("unknown opcode")
            print(line)

    def load_ast(mut self, lines: List[String], mut pos: Int) raises -> Int:
        var line = String(lines[pos].strip())
        pos += 1
        var sp = line.find(" ")
        var tab = line.find("\t")
        if sp < 0 or (tab >= 0 and tab < sp):
            sp = tab
        var text = line
        var rest = String("")
        if sp >= 0:
            text = String(line[byte=0:sp])
            rest = String(String(line[byte = sp + 1 :]).strip())
        if text == ";":
            return -1
        var types = node_types()
        var nt = types[text]
        if rest.byte_length() > 0:
            var is_digit = True
            for b in rest.as_bytes():
                if b < 48 or b > 57:
                    is_digit = False
            if is_digit:
                return self.add_node(nt, -1, -1, atol(rest), "")
            return self.add_node(nt, -1, -1, 0, rest)
        var left = self.load_ast(lines, pos)
        var right = self.load_ast(lines, pos)
        return self.add_node(nt, left, right, 0, "")


def main() raises:
    var f = open("rsc/input.txt", "r")
    var text = f.read()
    f.close()
    var lines = text.split("\n")
    var ls: List[String] = []
    for l in lines:
        ls.append(String(l))
    var g = Gen()
    var pos = 0
    var n = g.load_ast(ls, pos)
    g.code_gen(n)
    g.code_finish()
    g.list_code()
