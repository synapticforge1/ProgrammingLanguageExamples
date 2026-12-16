// Rosetta Code: Parsing/RPN to infix conversion - https://rosettacode.org/wiki/Parsing/RPN_to_infix_conversion
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data and output format (per-token trace in main_py's format, D56). See ATTRIBUTION.md.
import std.stdio, std.string, std.array, std.algorithm;

string parseRPN(in string e) {
    enum nPrec = 9;
    static struct Info { int prec; bool rAssoc; }
    immutable /*static*/ opa = ["^": Info(4, true),
                                "*": Info(3, false),
                                "/": Info(3, false),
                                "+": Info(2, false),
                                "-": Info(2, false)];

    static struct Sf { int prec; string expr; string rep; }
    Sf[] stack;
    writeln("TOKEN  STACK");
    foreach (immutable tok; e.split()) {
        if (tok in opa) {
            immutable op = opa[tok];
            immutable rhs = stack.back;
            stack.popBack();
            auto lhs = &stack.back;
            if (lhs.prec < op.prec ||
                (lhs.prec == op.prec && op.rAssoc))
                lhs.expr = "(" ~ lhs.expr ~ ")";
            lhs.rep = "Node(" ~ rhs.rep ~ ",'" ~ tok ~ "'," ~ lhs.rep ~ ")";
            lhs.expr ~= " " ~ tok ~ " ";
            lhs.expr ~= (rhs.prec < op.prec ||
                         (rhs.prec == op.prec && !op.rAssoc)) ?
                        "(" ~ rhs.expr ~ ")" :
                        rhs.expr;
            lhs.prec = op.prec;
        } else
            stack ~= Sf(nPrec, tok, "'" ~ tok ~ "'");
        writefln("%-7s[%s]", tok, stack.map!(f => f.rep).join(", "));
    }
    return stack[0].expr;
}

void main() {
    bool first = true;
    foreach (immutable test; ["3 4 2 * 1 5 - 2 3 ^ ^ / +",
                              "1 2 + 3 4 + ^ 5 6 + ^"]) {
        if (!first) writeln();
        first = false;
        immutable result = parseRPN(test);
        writeln("Input:  ", test);
        writeln("Output: ", result);
    }
}
