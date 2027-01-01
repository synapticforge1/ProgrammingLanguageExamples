# Rosetta Code: Compiler/AST interpreter - https://rosettacode.org/wiki/Compiler/AST_interpreter
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D59): reads rsc/input.txt when no file is given; it also reads the opened file (it read stdin), and divides and takes remainders like C (truncating toward zero; it used / and %, which give floats and floor results).
# Changed (D99): added the missing case for GreaterEqual; a program that used >= ended with "unknown tree type". A printed comparison gives 1 or 0 (it gave True or False).
import sys
import os
import re

class NodeType:
    nd_Ident = 0
    nd_String = 1
    nd_Integer = 2
    nd_Sequence = 3
    nd_If = 4
    nd_Prtc = 5
    nd_Prts = 6
    nd_Prti = 7
    nd_While = 8
    nd_Assign = 9
    nd_Negate = 10
    nd_Not = 11
    nd_Mul = 12
    nd_Div = 13
    nd_Mod = 14
    nd_Add = 15
    nd_Sub = 16
    nd_Lss = 17
    nd_Leq = 18
    nd_Gtr = 19
    nd_Geq = 20
    nd_Eql = 21
    nd_Neq = 22
    nd_And = 23
    nd_Or = 24

class Tree:
    def __init__(self, node_type, left=None, right=None, value=None):
        self.node_type = node_type
        self.left = left
        self.right = right
        self.value = value

string_pool = []
global_names = []
global_values = []

def error(fmt, *args):
    print("error: " + fmt % args)
    sys.exit(1)

def make_node(node_type, left, right):
    return Tree(node_type, left, right)

def make_leaf(node_type, value):
    return Tree(node_type, value=value)

def c_div(a, b):
    q = abs(a) // abs(b)
    return q if (a < 0) == (b < 0) else -q

def c_mod(a, b):
    return a - b * c_div(a, b)

def interp(x):
    if x is None:
        return 0
    if x.node_type == NodeType.nd_Integer:
        return x.value
    elif x.node_type == NodeType.nd_Ident:
        return global_values[x.value]
    elif x.node_type == NodeType.nd_String:
        return x.value
    elif x.node_type == NodeType.nd_Assign:
        global_values[x.left.value] = interp(x.right)
        return global_values[x.left.value]
    elif x.node_type == NodeType.nd_Add:
        return interp(x.left) + interp(x.right)
    elif x.node_type == NodeType.nd_Sub:
        return interp(x.left) - interp(x.right)
    elif x.node_type == NodeType.nd_Mul:
        return interp(x.left) * interp(x.right)
    elif x.node_type == NodeType.nd_Div:
        return c_div(interp(x.left), interp(x.right))
    elif x.node_type == NodeType.nd_Mod:
        return c_mod(interp(x.left), interp(x.right))
    elif x.node_type == NodeType.nd_Lss:
        return interp(x.left) < interp(x.right)
    elif x.node_type == NodeType.nd_Gtr:
        return interp(x.left) > interp(x.right)
    elif x.node_type == NodeType.nd_Leq:
        return interp(x.left) <= interp(x.right)
    elif x.node_type == NodeType.nd_Geq:
        return interp(x.left) >= interp(x.right)
    elif x.node_type == NodeType.nd_Eql:
        return interp(x.left) == interp(x.right)
    elif x.node_type == NodeType.nd_Neq:
        return interp(x.left) != interp(x.right)
    elif x.node_type == NodeType.nd_And:
        return interp(x.left) and interp(x.right)
    elif x.node_type == NodeType.nd_Or:
        return interp(x.left) or interp(x.right)
    elif x.node_type == NodeType.nd_Negate:
        return -interp(x.left)
    elif x.node_type == NodeType.nd_Not:
        return not interp(x.left)
    elif x.node_type == NodeType.nd_If:
        if interp(x.left):
            interp(x.right.left)
        else:
            interp(x.right.right)
        return 0
    elif x.node_type == NodeType.nd_While:
        while interp(x.left):
            interp(x.right)
        return 0
    elif x.node_type == NodeType.nd_Prtc:
        print(chr(interp(x.left)), end='')
        return 0
    elif x.node_type == NodeType.nd_Prti:
        print(int(interp(x.left)), end='')
        return 0
    elif x.node_type == NodeType.nd_Prts:
        print(string_pool[interp(x.left)], end='')
        return 0
    elif x.node_type == NodeType.nd_Sequence:
        interp(x.left)
        interp(x.right)
        return 0
    else:
        error("interp: unknown tree type %d\n", x.node_type)

def init_in(fn):
    global source_fp
    if fn == '':
        source_fp = sys.stdin
    else:
        source_fp = open(fn, "r")
        if source_fp is None:
            error("Can't open %s\n", fn)

def get_enum_value(name):
    atr = [
        ("Identifier", NodeType.nd_Ident),
        ("String", NodeType.nd_String),
        ("Integer", NodeType.nd_Integer),
        ("Sequence", NodeType.nd_Sequence),
        ("If", NodeType.nd_If),
        ("Prtc", NodeType.nd_Prtc),
        ("Prts", NodeType.nd_Prts),
        ("Prti", NodeType.nd_Prti),
        ("While", NodeType.nd_While),
        ("Assign", NodeType.nd_Assign),
        ("Negate", NodeType.nd_Negate),
        ("Not", NodeType.nd_Not),
        ("Multiply", NodeType.nd_Mul),
        ("Divide", NodeType.nd_Div),
        ("Mod", NodeType.nd_Mod),
        ("Add", NodeType.nd_Add),
        ("Subtract", NodeType.nd_Sub),
        ("Less", NodeType.nd_Lss),
        ("LessEqual", NodeType.nd_Leq),
        ("Greater", NodeType.nd_Gtr),
        ("GreaterEqual", NodeType.nd_Geq),
        ("Equal", NodeType.nd_Eql),
        ("NotEqual", NodeType.nd_Neq),
        ("And", NodeType.nd_And),
        ("Or", NodeType.nd_Or),
    ]
    for enum_text, node_type in atr:
        if enum_text == name:
            return node_type
    error("Unknown token %s\n", name)
    return -1

def read_line():
    return source_fp.readline()

def rtrim(text):
    return text.rstrip()

def fetch_string_offset(st):
    st = st[1:-1].replace("\\n", "\n").replace("\\\\", "\\")
    for i, s in enumerate(string_pool):
        if s == st:
            return i
    string_pool.append(st)
    return len(string_pool) - 1

def fetch_var_offset(name):
    for i, n in enumerate(global_names):
        if n == name:
            return i
    global_names.append(name)
    global_values.append(0)
    return len(global_names) - 1

def load_ast():
    yytext = read_line()
    yytext = rtrim(yytext)

    if yytext[0] == ';':
        return None
    tok = yytext.split()[0]
    node_type = get_enum_value(tok)

    p = yytext[len(tok):].strip()
    if p:
        if node_type == NodeType.nd_Ident:
            n = fetch_var_offset(p)
        elif node_type == NodeType.nd_Integer:
            n = int(p)
        elif node_type == NodeType.nd_String:
            n = fetch_string_offset(p)
        else:
            error("Unknown node type: %s\n", p)
        return make_leaf(node_type, n)

    left = load_ast()
    right = load_ast()
    return make_node(node_type, left, right)

if __name__ == "__main__":
    init_in(sys.argv[1] if len(sys.argv) > 1 else "rsc/input.txt")
    x = load_ast()
    interp(x)

