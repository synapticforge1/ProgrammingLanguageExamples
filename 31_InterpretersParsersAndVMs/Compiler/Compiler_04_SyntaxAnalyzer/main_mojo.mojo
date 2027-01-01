# Rosetta Code: Compiler/Syntax analyzer - https://rosettacode.org/wiki/Compiler/syntax_analyzer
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

comptime tk_eoi = 0
comptime tk_mul = 1
comptime tk_div = 2
comptime tk_mod = 3
comptime tk_add = 4
comptime tk_sub = 5
comptime tk_negate = 6
comptime tk_not = 7
comptime tk_assign = 14
comptime tk_if = 17
comptime tk_else = 18
comptime tk_while = 19
comptime tk_print = 20
comptime tk_putc = 21
comptime tk_lparen = 22
comptime tk_rparen = 23
comptime tk_lbrace = 24
comptime tk_rbrace = 25
comptime tk_semi = 26
comptime tk_comma = 27
comptime tk_ident = 28
comptime tk_integer = 29
comptime tk_string = 30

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


struct TokInfo(Copyable, Movable):
    var name: String
    var right_assoc: Bool
    var is_binary: Bool
    var is_unary: Bool
    var precedence: Int
    var node: Int

    def __init__(out self, name: String, binary: Bool, prec: Int, node: Int):
        self.name = name
        self.right_assoc = False
        self.is_binary = binary
        self.is_unary = False
        self.precedence = prec
        self.node = node


def token_table() -> List[TokInfo]:
    # must have same order as the tk_ constants; node numbers follow the nd_ order
    var t = List[TokInfo]()
    t.append(TokInfo("EOI", False, -1, -1))
    t.append(TokInfo("*", True, 13, 12))
    t.append(TokInfo("/", True, 13, 13))
    t.append(TokInfo("%", True, 13, 14))
    t.append(TokInfo("+", True, 12, 15))
    t.append(TokInfo("-", True, 12, 16))
    t.append(TokInfo("-", False, 14, nd_negate))
    t.append(TokInfo("!", False, 14, nd_not))
    t.append(TokInfo("<", True, 10, 17))
    t.append(TokInfo("<=", True, 10, 18))
    t.append(TokInfo(">", True, 10, 19))
    t.append(TokInfo(">=", True, 10, 20))
    t.append(TokInfo("==", True, 9, 21))
    t.append(TokInfo("!=", True, 9, 22))
    t.append(TokInfo("=", False, -1, nd_assign))
    t.append(TokInfo("&&", True, 5, 23))
    t.append(TokInfo("||", True, 4, 24))
    t.append(TokInfo("if", False, -1, nd_if))
    t.append(TokInfo("else", False, -1, -1))
    t.append(TokInfo("while", False, -1, nd_while))
    t.append(TokInfo("print", False, -1, -1))
    t.append(TokInfo("putc", False, -1, -1))
    t.append(TokInfo("(", False, -1, -1))
    t.append(TokInfo(")", False, -1, -1))
    t.append(TokInfo("{", False, -1, -1))
    t.append(TokInfo("}", False, -1, -1))
    t.append(TokInfo(";", False, -1, -1))
    t.append(TokInfo(",", False, -1, -1))
    t.append(TokInfo("Ident", False, -1, nd_ident))
    t.append(TokInfo("Integer literal", False, -1, nd_integer))
    t.append(TokInfo("String literal", False, -1, nd_string))
    return t^


def all_syms() -> Dict[String, Int]:
    return {
        "End_of_input": 0, "Op_multiply": 1, "Op_divide": 2, "Op_mod": 3,
        "Op_add": 4, "Op_subtract": 5, "Op_negate": 6, "Op_not": 7,
        "Op_less": 8, "Op_lessequal": 9, "Op_greater": 10, "Op_greaterequal": 11,
        "Op_equal": 12, "Op_notequal": 13, "Op_assign": 14, "Op_and": 15,
        "Op_or": 16, "Keyword_if": 17, "Keyword_else": 18, "Keyword_while": 19,
        "Keyword_print": 20, "Keyword_putc": 21, "LeftParen": 22, "RightParen": 23,
        "LeftBrace": 24, "RightBrace": 25, "Semicolon": 26, "Comma": 27,
        "Identifier": 28, "Integer": 29, "String": 30,
    }


def display_nodes() -> List[String]:
    return [
        "Identifier", "String", "Integer", "Sequence", "If", "Prtc", "Prts",
        "Prti", "While", "Assign", "Negate", "Not", "Multiply", "Divide", "Mod", "Add",
        "Subtract", "Less", "LessEqual", "Greater", "GreaterEqual", "Equal", "NotEqual",
        "And", "Or",
    ]


def pad_right(s: String, width: Int) -> String:
    var r = s
    for _ in range(width - s.byte_length()):
        r += " "
    return r


struct Parser(Movable):
    var lines: List[String]
    var pos: Int
    var err_line: String
    var err_col: String
    var tok: Int
    var tok_other: String
    var tokens: List[TokInfo]
    var syms: Dict[String, Int]
    var names: List[String]
    # node arena
    var n_type: List[Int]
    var n_left: List[Int]
    var n_right: List[Int]
    var n_value: List[String]
    var out: String

    def __init__(out self, var lines: List[String]):
        self.lines = lines^
        self.pos = 0
        self.err_line = "0"
        self.err_col = "0"
        self.tok = 0
        self.tok_other = ""
        self.tokens = token_table()
        self.syms = all_syms()
        self.names = display_nodes()
        self.n_type = List[Int]()
        self.n_left = List[Int]()
        self.n_right = List[Int]()
        self.n_value = List[String]()
        self.out = ""

    def error(self, msg: String):
        print("(" + self.err_line + ", " + self.err_col + ") " + msg)
        exit(1)

    def gettok(mut self):
        if self.pos >= len(self.lines):
            self.error("empty line")
        var line = String(self.lines[self.pos])
        self.pos += 1
        # line col name [value]: the value is the rest of the line (a string literal may hold spaces)
        var rest = String(line.strip())
        var fields = List[String]()
        for _ in range(3):
            var sp = rest.find(" ")
            if sp < 0:
                fields.append(rest)
                rest = ""
            else:
                var piece = String(rest[byte=0:sp])
                fields.append(piece)
                var tail = String(rest[byte=sp + 1 :])
                rest = String(tail.lstrip())
        if len(fields) < 3 or fields[2].byte_length() == 0:
            self.error("empty line")
        self.err_line = fields[0]
        self.err_col = fields[1]
        var tok_text = fields[2]
        var found = self.syms.get(tok_text)
        if not found:
            self.error("Unknown token " + tok_text)
            return
        self.tok = found.value()
        self.tok_other = ""
        if self.tok == tk_integer or self.tok == tk_ident or self.tok == tk_string:
            self.tok_other = rest

    def make_node(mut self, oper: Int, left: Int, right: Int = -1) -> Int:
        self.n_type.append(oper)
        self.n_left.append(left)
        self.n_right.append(right)
        self.n_value.append("")
        return len(self.n_type) - 1

    def make_leaf(mut self, oper: Int, value: String) -> Int:
        var i = self.make_node(oper, -1, -1)
        self.n_value[i] = value
        return i

    def expect(mut self, msg: String, s: Int):
        if self.tok == s:
            self.gettok()
            return
        self.error(
            msg + ": Expecting '" + self.tokens[s].name + "', found '"
            + self.tokens[self.tok].name + "'"
        )

    def expr(mut self, p: Int) -> Int:
        var x = -1
        if self.tok == tk_lparen:
            x = self.paren_expr()
        elif self.tok == tk_sub or self.tok == tk_add:
            var is_neg = self.tok == tk_sub
            self.gettok()
            var node = self.expr(self.tokens[tk_negate].precedence)
            if is_neg:
                x = self.make_node(nd_negate, node)
            else:
                x = node
        elif self.tok == tk_not:
            self.gettok()
            var inner = self.expr(self.tokens[tk_not].precedence)
            x = self.make_node(nd_not, inner)
        elif self.tok == tk_ident:
            x = self.make_leaf(nd_ident, String(self.tok_other))
            self.gettok()
        elif self.tok == tk_integer:
            x = self.make_leaf(nd_integer, String(self.tok_other))
            self.gettok()
        else:
            self.error("Expecting a primary, found: " + self.tokens[self.tok].name)

        while self.tokens[self.tok].is_binary and self.tokens[self.tok].precedence >= p:
            var op = self.tok
            self.gettok()
            var q = self.tokens[op].precedence
            if not self.tokens[op].right_assoc:
                q += 1
            # Note (Mojo 1.2): the warning "self recursive call will cause an infinite loop" is wrong; the loop
            # ends at the first token that is not a binary operator.
            var node = self.expr(q)
            x = self.make_node(self.tokens[op].node, x, node)
        return x

    def paren_expr(mut self) -> Int:
        self.expect("paren_expr", tk_lparen)
        var node = self.expr(0)
        self.expect("paren_expr", tk_rparen)
        return node

    def stmt(mut self) -> Int:
        var t = -1
        if self.tok == tk_if:
            self.gettok()
            var e = self.paren_expr()
            var s = self.stmt()
            var s2 = -1
            if self.tok == tk_else:
                self.gettok()
                s2 = self.stmt()
            var inner = self.make_node(nd_if, s, s2)
            t = self.make_node(nd_if, e, inner)
        elif self.tok == tk_putc:
            self.gettok()
            var e = self.paren_expr()
            t = self.make_node(nd_prtc, e)
            self.expect("Putc", tk_semi)
        elif self.tok == tk_print:
            self.gettok()
            self.expect("Print", tk_lparen)
            while True:
                var e: Int
                if self.tok == tk_string:
                    var leaf = self.make_leaf(nd_string, String(self.tok_other))
                    e = self.make_node(nd_prts, leaf)
                    self.gettok()
                else:
                    var ex = self.expr(0)
                    e = self.make_node(nd_prti, ex)
                t = self.make_node(nd_sequence, t, e)
                if self.tok != tk_comma:
                    break
                self.gettok()
            self.expect("Print", tk_rparen)
            self.expect("Print", tk_semi)
        elif self.tok == tk_semi:
            self.gettok()
        elif self.tok == tk_ident:
            var v = self.make_leaf(nd_ident, String(self.tok_other))
            self.gettok()
            self.expect("assign", tk_assign)
            var e = self.expr(0)
            t = self.make_node(nd_assign, v, e)
            self.expect("assign", tk_semi)
        elif self.tok == tk_while:
            self.gettok()
            var e = self.paren_expr()
            var s = self.stmt()
            t = self.make_node(nd_while, e, s)
        elif self.tok == tk_lbrace:
            self.gettok()
            while self.tok != tk_rbrace and self.tok != tk_eoi:
                var s = self.stmt()
                t = self.make_node(nd_sequence, t, s)
            self.expect("Lbrace", tk_rbrace)
        elif self.tok == tk_eoi:
            pass
        else:
            self.error("Expecting start of statement, found: " + self.tokens[self.tok].name)
        return t

    def parse(mut self) -> Int:
        var t = -1
        self.gettok()
        while True:
            var s = self.stmt()
            t = self.make_node(nd_sequence, t, s)
            if self.tok == tk_eoi or t == -1:
                break
        return t

    def prt_ast(mut self, t: Int):
        if t == -1:
            self.out += ";\n"
            return
        var ty = self.n_type[t]
        self.out += pad_right(self.names[ty], 14)
        if ty == nd_ident or ty == nd_integer or ty == nd_string:
            self.out += self.n_value[t] + "\n"
        else:
            self.out += "\n"
            self.prt_ast(self.n_left[t])
            self.prt_ast(self.n_right[t])


def main() raises:
    var text: String
    with open("rsc/input.txt", "r") as f:
        text = f.read()
    var lines = List[String]()
    for piece in text.split("\n"):
        lines.append(String(piece))
    var p = Parser(lines^)
    var t = p.parse()
    p.prt_ast(t)
    print(p.out, end="")
