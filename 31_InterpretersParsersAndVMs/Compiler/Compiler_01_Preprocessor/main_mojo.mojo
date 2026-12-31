# Rosetta Code: Compiler/Preprocessor - https://rosettacode.org/wiki/Compiler/Preprocessor
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no regex library, so the tokenizer is a hand-written scanner that follows the same rules, in the same
# order, as the Python regex alternation.
from std.sys import argv

comptime max_include_depth = 5
comptime k_literal = 0
comptime k_include = 1
comptime k_constant = 2
comptime k_macro = 3
comptime k_call = 4


struct Token(Copyable):
    var kind: Int
    var name: String
    var params: String
    var expr: String
    var start: Int
    var end: Int

    def __init__(out self, kind: Int, name: String, params: String, expr: String, start: Int, end: Int):
        self.kind = kind
        self.name = name
        self.params = params
        self.expr = expr
        self.start = start
        self.end = end


struct Macro(Copyable):
    var params: List[String]
    var expr: String

    def __init__(out self, var params: List[String], expr: String):
        self.params = params^
        self.expr = expr


def at(b: List[UInt8], i: Int) -> Int:
    if i < len(b):
        return Int(b[i])
    return -1


def is_ident_start(c: Int) -> Bool:
    return c == 95 or (c >= 65 and c <= 90) or (c >= 97 and c <= 122)


def is_word(c: Int) -> Bool:
    return is_ident_start(c) or (c >= 48 and c <= 57)



def has_prefix(b: List[UInt8], i: Int, lit: String) -> Bool:
    var k = i
    for c in lit.as_bytes():
        if at(b, k) != Int(c):
            return False
        k += 1
    return True


def is_blank(c: Int) -> Bool:
    return c == 32 or c == 9


def ident_end(b: List[UInt8], i: Int) -> Int:
    if not is_ident_start(at(b, i)):
        return i
    var j = i + 1
    while is_word(at(b, j)):
        j += 1
    return j


# End of line starting at i (index of the "\n" or the end of the text).
def line_end(b: List[UInt8], i: Int) -> Int:
    var j = i
    while j < len(b) and at(b, j) != 10:
        j += 1
    return j


# Parameter list pattern [_a-zA-Z0-9., \t]*? followed by ")": returns the index of ")" or -1.
def params_end(b: List[UInt8], i: Int) -> Int:
    var j = i
    while True:
        var c = at(b, j)
        if c == 41:
            return j
        if is_word(c) or c == 46 or c == 44 or is_blank(c):
            j += 1
        else:
            return -1


# The next token at position i; rules are tried in the order of the Python TOKEN_RULES.
def next_token(src: String, b: List[UInt8], i: Int) -> Token:
    var c = at(b, i)
    if c == 34:  # string "[^"\n]*?"
        var j = i + 1
        while at(b, j) != -1 and at(b, j) != 34 and at(b, j) != 10:
            j += 1
        if at(b, j) == 34:
            return Token(k_literal, "", "", String(src[byte=i:j + 1]), i, j + 1)
    if c == 47 and at(b, i + 1) == 42:  # comment /*.*?*/ (no newline inside)
        var j = i + 2
        while at(b, j) != -1 and at(b, j) != 10:
            if at(b, j) == 42 and at(b, j + 1) == 47:
                return Token(k_literal, "", "", String(src[byte=i:j + 2]), i, j + 2)
            j += 1
    if c != 35:  # literal [^#]+
        var j = i
        while at(b, j) != -1 and at(b, j) != 35:
            j += 1
        return Token(k_literal, "", "", String(src[byte=i:j]), i, j)
    var at_bol = i == 0 or at(b, i - 1) == 10
    if at_bol and has_prefix(b, i, "#include"):
        var j = i + 8
        if is_blank(at(b, j)):
            while is_blank(at(b, j)):
                j += 1
            if at(b, j) == 34:
                var e = ident_end(b, j + 1)
                while at(b, e) == 46 or at(b, e) == 47 or is_word(at(b, e)):
                    e += 1
                if e > j + 1 and at(b, e) == 34:
                    var k = e + 1
                    while is_blank(at(b, k)):
                        k += 1
                    if at(b, k) == -1 or at(b, k) == 10:
                        return Token(k_include, "", "", String(src[byte=j + 1:e]), i, k)
    if at_bol and has_prefix(b, i, "#define"):
        var j = i + 7
        if is_blank(at(b, j)):
            while is_blank(at(b, j)):
                j += 1
            var e = ident_end(b, j)
            if e > j and at(b, e) == 32:  # constant: ident then spaces then the rest of the line
                var k = e
                while at(b, k) == 32:
                    k += 1
                var le = line_end(b, k)
                return Token(k_constant, String(src[byte=j:e]), "", String(src[byte=k:le]), i, le)
        # macro: "#define" followed by exactly one blank
        var m = i + 7
        if is_blank(at(b, m)):
            m += 1
            var e = ident_end(b, m)
            if e > m and at(b, e) == 40:
                var pe = params_end(b, e + 1)
                if pe != -1 and at(b, pe + 1) == 32:
                    var k = pe + 1
                    while at(b, k) == 32:
                        k += 1
                    var le = line_end(b, k)
                    return Token(k_macro, String(src[byte=m:e]), String(src[byte=e + 1:pe]), String(src[byte=k:le]), i, le)
    # call: #ident(params)#
    var e = ident_end(b, i + 1)
    if e > i + 1 and at(b, e) == 40:
        var pe = params_end(b, e + 1)
        if pe != -1 and at(b, pe + 1) == 35:
            return Token(k_call, String(src[byte=i + 1:e]), String(src[byte=e + 1:pe]), "", i, pe + 2)
    return Token(k_literal, "", "", "#", i, i + 1)  # illegal: a single character, written as is


def parse_parameters(params: String) raises -> List[String]:
    var out = List[String]()
    for p in params.split(","):
        out.append(String(String(p).strip()))
    return out^


# Replace each whole word found in `names` (parallel to `values`) by its value (Python: re.sub with \b...\b).
def replace_words(text: String, names: List[String], values: List[String]) -> String:
    var b = List[UInt8](text.as_bytes())
    var out = String()
    var i = 0
    while i < len(b):
        if is_word(at(b, i)):
            var j = i
            while is_word(at(b, j)):
                j += 1
            var word = String(text[byte=i:j])
            var done = False
            for k in range(len(names)):
                if names[k] == word:
                    out += values[k]
                    done = True
                    break
            if not done:
                out += word
            i = j
        else:
            out += String(text[byte=i:i + 1])
            i += 1
    return out^


def error_at(msg: String, source: List[UInt8], filename: String, token: Token) -> Error:
    var line_num = 1
    for k in range(token.start):
        if source[k] == 10:
            line_num += 1
    return Error(msg, " (", filename, ":", line_num, ")")


# Python repr of the macros dict: {'name': ('expr with {0} slots', n_args), ...}
def macros_repr(macros: Dict[String, Macro]) -> String:
    var parts = List[String]()
    for e in macros.items():
        var slots = List[String]()
        for k in range(len(e.value.params)):
            slots.append("{" + String(k) + "}")
        var expr = replace_words(e.value.expr, e.value.params, slots)
        parts.append(repr(e.key) + ": (" + repr(expr) + ", " + String(len(e.value.params)) + ")")
    return "{" + ", ".join(parts) + "}"


def preprocess(
    text: String,
    filename: String,
    mut out: String,
    debug: Bool,
    mut constants: Dict[String, String],
    include_depth: Int,
    mut macros: Dict[String, Macro],
) raises:
    var b = List[UInt8](text.as_bytes())
    var left_strip = False
    var i = 0
    while i < len(b):
        var token = next_token(text, b, i)
        i = token.end
        if token.kind == k_literal:
            if left_strip:
                if token.expr.startswith("\n"):
                    out += String(token.expr[byte=1:])
                else:
                    out += token.expr
                left_strip = False
            else:
                out += token.expr
        elif token.kind == k_constant:
            if debug:
                out += "/* Define " + token.name + " as " + token.expr + " */\n"
            if token.name in constants:
                raise error_at("illegal constant redefinition '" + token.name + "'", b, filename, token)
            constants[token.name] = token.expr
            left_strip = True
        elif token.kind == k_include:
            if include_depth + 1 > max_include_depth:
                raise error_at("maximum include depth reached", b, filename, token)
            if debug:
                out += "/* Include " + token.expr + " */\n"
            var fd = open(token.expr, "r")
            var inc = fd.read()
            fd.close()
            preprocess(inc, filename, out, debug, constants, include_depth + 1, macros)
            if debug:
                out += "/* End " + token.expr + " */\n"
            left_strip = True
        elif token.kind == k_macro:
            if debug:
                out += "/* Define " + token.name + "(" + token.params + ") as " + token.expr + " */\n"
            if token.name in macros:
                raise error_at("illegal macro redefinition '" + token.name + "'", b, filename, token)
            var params = parse_parameters(token.params)
            # parameters become positional slots, as parse_expression does
            macros[token.name] = Macro(params^, token.expr)
            left_strip = True
        elif token.kind == k_call:
            var args = parse_parameters(token.params)
            var found = token.name in macros
            var n_args = 0
            if found:
                n_args = len(macros[token.name].params)
            if debug:
                if len(args) > 0:
                    var used = List[String]()
                    used.append(token.name)
                    used.extend(args.copy())
                    var head = List[String]()
                    for k in range(len(used) - 1):
                        head.append(used[k])
                    out += "/* Use " + ", ".join(head) + " and " + used[len(used) - 1] + " */ "
                else:
                    out += "/* Use " + token.name + " */ "
            if len(args) != n_args:
                # Python prints this diagnostic on stdout, which is also the output stream
                out += token.name + " " + String(len(args)) + " " + String(n_args) + " " + macros_repr(macros) + "\n"
                out += String(text[byte=token.start:token.end])
            else:
                var expr = String()
                if found:
                    expr = replace_words(macros[token.name].expr, macros[token.name].params, args)
                var names = List[String]()
                var values = List[String]()
                for e in constants.items():
                    names.append(e.key)
                    values.append(e.value)
                out += replace_words(expr, names, values)
            left_strip = False


def main() raises:
    var path = "rsc/input.txt"
    var debug = False
    var outpath = String()
    var have_in = False
    var args = argv()
    for k in range(1, len(args)):
        var a = String(args[k])
        if a == "--debug" or a == "-d":
            debug = True
        elif not have_in:
            path = a
            have_in = True
        else:
            outpath = a
    var fd = open(path, "r")
    var source = fd.read()
    fd.close()
    var out = String()
    var constants = Dict[String, String]()
    var macros = Dict[String, Macro]()
    preprocess(source, path, out, debug, constants, 0, macros)
    if len(outpath.as_bytes()) > 0:
        with open(outpath, "w") as f:
            f.write(out)
    else:
        print(out, end="")
