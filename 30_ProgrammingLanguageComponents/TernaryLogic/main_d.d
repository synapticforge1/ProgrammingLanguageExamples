// Rosetta Code: Ternary logic - https://rosettacode.org/wiki/Ternary_logic
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for the current LDC (an explicit cast in opUnary). See ATTRIBUTION.md.
import std.stdio;

struct Trit {
    private enum Val : byte { F = -1, M, T }
    private Val t;
    alias t this;
    static immutable Trit[3] vals = [{Val.F}, {Val.T}, {Val.M}];
    static immutable F = Trit(Val.F); // Not necessary but handy.
    static immutable M = Trit(Val.M);
    static immutable T = Trit(Val.T);

    // names as the other languages print them: operands padded to five columns
    string pad() const pure nothrow {
        return t == Val.F ? "FALSE" : t == Val.T ? "TRUE " : "MAYBE";
    }

    string toString() const pure nothrow {
        return t == Val.F ? "FALSE" : t == Val.T ? "TRUE" : "MAYBE";
    }

    Trit opUnary(string op)() const pure nothrow
    if (op == "~") {
        return Trit(cast(Val)(-t));
    }

    Trit opBinary(string op)(in Trit b) const pure nothrow
    if (op == "&") {
        return t < b ? this : b;
    }

    Trit opBinary(string op)(in Trit b) const pure nothrow
    if (op == "|") {
        return t > b ? this : b;
    }

    Trit opBinary(string op)(in Trit b) const pure nothrow
    if (op == "^") {
        return ~(this == b);
    }

    Trit opEquals(in Trit b) const pure nothrow {
        return Trit(cast(Val)(t * b));
    }

    Trit imply(in Trit b) const pure nothrow {
        return -t > b ? ~this : b;
    }
}

void showOperation(string op)(in string opName) {
    writef("\nTrit logical %s, '%s'\n", opName, op);
    foreach (immutable a; Trit.vals)
        foreach (immutable b; Trit.vals)
            writef("  %s %s %s = %s\n", a.pad, op, b.pad, mixin("a " ~ op ~ " b"));
}

void main() {
    writeln("\nTrit logical inverse, '~'");
    foreach (const a; Trit.vals)
        writefln("  ~%s = %s", a.pad, ~a);

    showOperation!"&"("and");
    showOperation!"|"("or");
    showOperation!"^"("exclusive-or");
}
