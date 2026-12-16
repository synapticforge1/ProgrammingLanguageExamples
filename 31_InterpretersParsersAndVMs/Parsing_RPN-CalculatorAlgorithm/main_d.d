// Rosetta Code: Parsing/RPN calculator algorithm - https://rosettacode.org/wiki/Parsing/RPN_calculator_algorithm
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The stack is printed as main_py does: a list of floats in Python's repr (double instead of real, so the values
// match; 13 decimals, zeros trimmed, ".0" on whole numbers).
import std.stdio, std.string, std.conv, std.typetuple, std.array, std.algorithm, std.format;

string repr(double v) {
    // Phobos prints 6 digits; every value here has at most 13 decimals and is exact, so print 13 and trim the zeros.
    string s = format("%.13f", v).stripRight('0');
    return s.endsWith(".") ? s ~ "0" : s;
}

void main() {
    auto input = "3 4 2 * 1 5 - 2 3 ^ ^ / +";
    double[] stack;
    foreach (tok; input.split()) {
        switch (tok) {
            foreach (o; TypeTuple!("+", "-", "*", "/", "^")) {
                case o:
                    mixin("stack[$ - 2]" ~
                          (o == "^" ? "^^" : o) ~ "=stack[$ - 1];");
                    stack.length--;
                    break;
            }
            break;
            default:
                stack ~= to!double(tok);
        }
        writefln("%s [%s]", tok, stack.map!repr.join(", "));
    }
}
