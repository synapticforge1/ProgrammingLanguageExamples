// Rosetta Code: S-expressions - https://rosettacode.org/wiki/S-expressions
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for the current Phobos (std.variant.Variant is no longer pure). See ATTRIBUTION.md.
import std.stdio, std.conv, std.algorithm, std.variant, std.uni,
       std.functional, std.string, std.array;

alias Sexp = Variant;

struct Symbol {
    private string name;
    string toString() @safe const pure nothrow { return name; }
}

// @safe pure dropped: the current Phobos Variant is neither.
Sexp parseSexp(string txt) /*nothrow*/ {
    static bool isIdentChar(in char c) @safe pure nothrow {
        return c.isAlpha || "0123456789!@#-".representation.canFind(c);
    }

    size_t pos = 0;

    Sexp _parse() /*nothrow*/ {
        auto i = pos + 1;
        scope (exit)
            pos = i;
        if (txt[pos] == '"') {
            while (txt[i] != '"' && i < txt.length)
                i++;
            i++;
            return Sexp(txt[pos + 1 .. i - 1]);
        } else if (txt[pos].isNumber) {
            while (txt[i].isNumber && i < txt.length)
                i++;
            if (txt[i] == '.') {
                i++;
                while (txt[i].isNumber && i < txt.length)
                    i++;
                auto aux = txt[pos .. i]; //
                return aux.parse!double.Sexp;
            }
            auto aux = txt[pos .. i]; //
            return aux.parse!ulong.Sexp;
        } else if (isIdentChar(txt[pos])) {
            while (isIdentChar(txt[i]) && i < txt.length)
                i++;
            return Sexp(Symbol(txt[pos .. i]));
        } else if (txt[pos] == '(') {
            Sexp[] lst;
            while (txt[i] != ')') {
                while (txt[i].isWhite)
                    i++;
                pos = i;
                lst ~= _parse;
                i = pos;
                while (txt[i].isWhite)
                    i++;
            }
            i = pos + 1;
            return Sexp(lst);
        }
        return Sexp(null);
    }

    txt = txt.find!(not!isWhite);
    return _parse;
}

// The list written back on one line; strings are always quoted.
void writeSexp(Sexp expr) {
    if (expr.type == typeid(string)) {
        write('"', expr, '"');
    } else if (expr.type == typeid(Sexp[])) {
        '('.write;
        auto arr = expr.get!(Sexp[]);
        foreach (immutable i, e; arr) {
            e.writeSexp;
            if (i + 1 < arr.length)
                ' '.write;
        }
        ')'.write;
    } else {
        expr.write;
    }
}

// The parsed list as Python prints it: strings and symbols in single quotes, numbers bare.
void reprSexp(Sexp expr) {
    if (expr.type == typeid(string) || expr.type == typeid(Symbol)) {
        write('\'', expr, '\'');
    } else if (expr.type == typeid(Sexp[])) {
        '['.write;
        auto arr = expr.get!(Sexp[]);
        foreach (immutable i, e; arr) {
            e.reprSexp;
            if (i + 1 < arr.length)
                ", ".write;
        }
        ']'.write;
    } else {
        expr.write;
    }
}

void main() {
    immutable input = " ( ( data \"quoted data\" 123 4.5)\n         (data (123 (4.5) \"(more\" \"data)\")))";
    writeln("Input S-expression: '", input.replace("\n", "\\n"), "'");
    auto pTest = input.parseSexp;
    "\nParsed to Python: ".write;
    pTest.reprSexp;
    "\n\nThen back to: '".write;
    pTest.writeSexp;
    "'".writeln;
}
