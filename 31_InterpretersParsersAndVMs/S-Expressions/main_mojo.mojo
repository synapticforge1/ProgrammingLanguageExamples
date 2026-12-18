# Rosetta Code: S-expressions - https://rosettacode.org/wiki/S-expressions
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no regex library, so the tokenizer (the Python term_regex) is a hand-written byte scanner.

comptime kind_list = 0
comptime kind_int = 1
comptime kind_float = 2
comptime kind_str = 3


struct Tree(Copyable, Movable):
    # Nodes are parallel lists; a list node keeps the indexes of its children.
    var kinds: List[Int]
    var texts: List[String]
    var ints: List[Int]
    var floats: List[Float64]
    var children: List[List[Int]]

    def __init__(out self):
        self.kinds = []
        self.texts = []
        self.ints = []
        self.floats = []
        self.children = []

    def add(mut self, kind: Int, text: String, i: Int, f: Float64) -> Int:
        self.kinds.append(kind)
        self.texts.append(text)
        self.ints.append(i)
        self.floats.append(f)
        self.children.append(List[Int]())
        return len(self.kinds) - 1


def is_space(c: UInt8) -> Bool:
    return c == 32 or (c >= 9 and c <= 13)


def is_digit(c: UInt8) -> Bool:
    return c >= 48 and c <= 57


# Python: -?\d+\.\d+ | -?\d+ (the whole token must be a number)
def is_number(s: String) -> Bool:
    var b = s.as_bytes()
    var n = len(b)
    var i = 0
    if i < n and b[i] == 45:
        i += 1
    var d = 0
    while i < n and is_digit(b[i]):
        i += 1
        d += 1
    if d == 0:
        return False
    if i == n:
        return True
    if b[i] != 46:
        return False
    i += 1
    var e = 0
    while i < n and is_digit(b[i]):
        i += 1
        e += 1
    return e > 0 and i == n


def parse_sexp(sexp: String, mut tree: Tree) raises -> Int:
    var b = sexp.as_bytes()
    var n = len(b)
    var stack: List[List[Int]] = []
    var out: List[Int] = []
    var i = 0
    while i < n:
        var c = b[i]
        if is_space(c):
            i += 1
        elif c == 40:
            stack.append(out.copy())
            out = List[Int]()
            i += 1
        elif c == 41:
            if len(stack) == 0:
                raise Error("Trouble with nesting of brackets")
            var node = tree.add(kind_list, "", 0, 0.0)
            tree.children[node] = out.copy()
            out = stack.pop()
            out.append(node)
            i += 1
        elif c == 34 and sexp.find('"', i + 1) >= 0:
            var j = sexp.find('"', i + 1)
            var body = String(sexp[byte = i + 1 : j])
            out.append(tree.add(kind_str, body, 0, 0.0))
            i = j + 1
        else:
            var j = i
            while j < n and not is_space(b[j]) and b[j] != 40 and b[j] != 41 and b[j] != 94:
                j += 1
            if j == i:
                j = i + 1  # a stray '^' is skipped
                i = j
                continue
            var tok = String(sexp[byte = i : j])
            if is_number(tok):
                var v = atof(tok)
                if v == Float64(Int(v)):
                    out.append(tree.add(kind_int, "", Int(v), 0.0))
                else:
                    out.append(tree.add(kind_float, "", 0, v))
            else:
                out.append(tree.add(kind_str, tok, 0, 0.0))
            i = j
    if len(stack) != 0:
        raise Error("Trouble with nesting of brackets")
    return out[0]


def needs_quotes(s: String) -> Bool:
    for c in s.as_bytes():
        if is_space(c) or c == 40 or c == 41:
            return True
    return False


# Python repr of the parsed value, e.g. [['data', 123, 4.5]]
def py_repr(tree: Tree, idx: Int) -> String:
    var k = tree.kinds[idx]
    if k == kind_list:
        var parts: List[String] = []
        for c in tree.children[idx]:
            parts.append(py_repr(tree, c))
        return "[" + ", ".join(parts) + "]"
    if k == kind_int:
        return String(tree.ints[idx])
    if k == kind_float:
        return String(tree.floats[idx])
    return repr(tree.texts[idx])


def print_sexp(tree: Tree, idx: Int) -> String:
    var k = tree.kinds[idx]
    if k == kind_list:
        var parts: List[String] = []
        for c in tree.children[idx]:
            parts.append(print_sexp(tree, c))
        return "(" + " ".join(parts) + ")"
    if k == kind_int:
        return String(tree.ints[idx])
    if k == kind_float:
        return String(tree.floats[idx])
    var s = tree.texts[idx]
    if needs_quotes(s):
        return '"' + s + '"'
    return s


def main() raises:
    var sexp = ''' ( ( data "quoted data" 123 4.5)
         (data (123 (4.5) "(more" "data)")))'''

    print("Input S-expression:", repr(sexp))
    var tree = Tree()
    var root = parse_sexp(sexp, tree)
    print("\nParsed to Python:", py_repr(tree, root))

    print("\nThen back to: '" + print_sexp(tree, root) + "'")
