# Rosetta Code: Parsing/RPN to infix conversion - https://rosettacode.org/wiki/Parsing/RPN_to_infix_conversion
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: Python's Node objects (and the str/Node mixed stack) become entries in an index-linked arena, since a
# Mojo struct cannot hold another instance of itself and a stack cannot mix String and struct values.


def prec_dict() -> Dict[String, Int]:
    return {"^": 4, "*": 3, "/": 3, "+": 2, "-": 2}


def assoc_dict() -> Dict[String, Int]:
    return {"^": 1, "*": 0, "/": 0, "+": 0, "-": 0}


struct Arena(Copyable, Movable):
    # Entry i is a plain token (is_node[i] False, text[i]) or a Node(x, op, y) with x, y indices into the arena.
    var is_node: List[Bool]
    var text: List[String]
    var op: List[String]
    var x: List[Int]
    var y: List[Int]
    var prec: Dict[String, Int]
    var assoc: Dict[String, Int]

    def __init__(out self):
        self.is_node = []
        self.text = []
        self.op = []
        self.x = []
        self.y = []
        self.prec = prec_dict()
        self.assoc = assoc_dict()

    def add_token(mut self, token: String) -> Int:
        self.is_node.append(False)
        self.text.append(token)
        self.op.append("")
        self.x.append(-1)
        self.y.append(-1)
        return len(self.is_node) - 1

    def add_node(mut self, x: Int, op: String, y: Int) -> Int:
        self.is_node.append(True)
        self.text.append("")
        self.op.append(op)
        self.x.append(x)
        self.y.append(y)
        return len(self.is_node) - 1

    def precedence(self, i: Int) -> Int:
        return self.prec.get(self.op[i], 9)


def node_repr(a: Arena, i: Int) -> String:
    if not a.is_node[i]:
        return repr(a.text[i])
    return "Node(" + node_repr(a, a.x[i]) + "," + repr(a.op[i]) + "," + node_repr(a, a.y[i]) + ")"


def node_str(a: Arena, i: Int) -> String:
    if not a.is_node[i]:
        return a.text[i]
    var op = a.op[i]
    var me = a.precedence(i)
    var assocright = a.assoc.get(op, 0) == 1
    var xi = a.x[i]
    var yi = a.y[i]

    # left side string (Python: self.y)
    var str_y = node_str(a, yi)
    var y_is_node = a.is_node[yi]
    var y_lt = y_is_node and a.precedence(yi) < me
    var y_eq = y_is_node and a.precedence(yi) == me
    if y_lt or (y_eq and assocright) or (str_y.startswith("-") and assocright):
        str_y = "(" + str_y + ")"

    # right side string and operator (Python: self.x)
    var str_x = node_str(a, xi)
    var str_op = op
    var x_is_node = a.is_node[xi]
    if op == "+" and not x_is_node and str_x.startswith("-"):
        var rest = String(str_x[byte=1 : str_x.byte_length()])
        str_x = rest
        str_op = "-"
    elif op == "-" and not x_is_node and str_x.startswith("-"):
        var rest = String(str_x[byte=1 : str_x.byte_length()])
        str_x = rest
        str_op = "+"
    else:
        var x_lt = x_is_node and a.precedence(xi) < me
        var x_eq = x_is_node and a.precedence(xi) == me
        if x_lt or (x_eq and not assocright and a.op[xi] != op):
            str_x = "(" + str_x + ")"
    return str_y + " " + str_op + " " + str_x


def stack_repr(a: Arena, stack: List[Int]) -> String:
    var parts: List[String] = []
    for i in stack:
        parts.append(node_repr(a, i))
    return "[" + ", ".join(parts) + "]"


def rpn_to_infix(s: String, verbose: Bool = False) -> String:
    if verbose:
        print("TOKEN  STACK")
    var a = Arena()
    var stack: List[Int] = []
    var prec = prec_dict()
    for piece in s.split():
        var token = String(piece)
        if token in prec:
            var x = stack.pop()
            var y = stack.pop()
            stack.append(a.add_node(x, token, y))
        else:
            stack.append(a.add_token(token))
        if verbose:
            var pad = String("")
            for _ in range(7 - token.byte_length()):
                pad += " "
            print(token + pad + stack_repr(a, stack))
    return node_str(a, stack[0])


def main():
    var test = "3 4 2 * 1 5 - 2 3 ^ ^ / +"
    var result = rpn_to_infix(test, verbose=True)
    print("Input: ", test)
    print("Output:", result)

    print()

    test = "1 2 + 3 4 + ^ 5 6 + ^"
    result = rpn_to_infix(test, verbose=True)
    print("Input: ", test)
    print("Output:", result)
