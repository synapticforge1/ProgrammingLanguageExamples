// Rosetta Code: Ternary logic - https://rosettacode.org/wiki/Ternary_logic
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A trit is -1 (FALSE), 0 (MAYBE) or 1 (TRUE): and is the minimum, or the maximum, not the negation.
int t_not (int a) { return -a; }
int t_and (int a, int b) { return a < b ? a : b; }
int t_or (int a, int b) { return a > b ? a : b; }
// exclusive-or: the negation of equivalence (the product)
int t_xor (int a, int b) { return -(a * b); }

// the operand form pads TRUE to five columns, as the other languages print it
string pad (int a) { return a == 1 ? "TRUE " : (a == -1 ? "FALSE" : "MAYBE"); }
string res (int a) { return a == 1 ? "TRUE" : (a == -1 ? "FALSE" : "MAYBE"); }

delegate int TritOp (int a, int b);

void show_op (TritOp f, string name, string sym) {
    int[] values = { -1, 1, 0 };
    print ("\nTrit logical %s, '%s'\n", name, sym);
    foreach (int a in values) {
        foreach (int b in values) {
            print ("  %s %s %s = %s\n", pad (a), sym, pad (b), res (f (a, b)));
        }
    }
}

void main () {
    int[] values = { -1, 1, 0 };
    print ("\nTrit logical inverse, '~'\n");
    foreach (int a in values) {
        print ("  ~%s = %s\n", pad (a), res (t_not (a)));
    }
    show_op (t_and, "and", "&");
    show_op (t_or, "or", "|");
    show_op (t_xor, "exclusive-or", "^");
}
