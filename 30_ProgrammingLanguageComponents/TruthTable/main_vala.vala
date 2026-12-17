// Rosetta Code: Truth table - https://rosettacode.org/wiki/Truth_table
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Vala has no eval, so a small recursive-descent evaluator reads the infix text (single-letter variables; & binds tighter than ^, ^ tighter than |; parentheses).
class Evaluator : Object {
    string text;
    int[] env;
    int pos = 0;

    public Evaluator (string text, int[] env) {
        this.text = text;
        this.env = env;
    }

    char peek () {
        while (pos < text.length && text[pos] == ' ') pos++;
        return pos < text.length ? (char) text[pos] : (char) 0;
    }

    public int parse_or () {
        int v = parse_xor ();
        while (peek () == '|') { pos++; v |= parse_xor (); }
        return v;
    }

    int parse_xor () {
        int v = parse_and ();
        while (peek () == '^') { pos++; v ^= parse_and (); }
        return v;
    }

    int parse_and () {
        int v = parse_atom ();
        while (peek () == '&') { pos++; v &= parse_atom (); }
        return v;
    }

    int parse_atom () {
        char c = peek ();
        pos++;
        if (c == '(') {
            int v = parse_or ();
            peek ();
            pos++; // the closing parenthesis
            return v;
        }
        return env[(int) c];
    }
}

void main () {
    while (true) {
        stdout.printf ("\nBoolean expression: ");
        stdout.flush ();
        string? line = stdin.read_line ();
        string bexp = line == null ? "" : line.strip ();
        if (bexp == "") break;
        char[] names = {};
        for (int i = 0; i < bexp.length; i++) {
            char c = (char) bexp[i];
            if (c < 'A' || c > 'Z') continue;
            bool seen = false;
            foreach (char x in names) if (x == c) seen = true;
            if (!seen) names += c;
        }
        var head = new StringBuilder ();
        for (int i = 0; i < names.length; i++) {
            if (i > 0) head.append (" ");
            head.append_c (names[i]);
        }
        print ("\n%s : %s\n", head.str, bexp);
        for (int mask = 0; mask < (1 << names.length); mask++) {
            int[] env = new int[256];
            var row = new StringBuilder ();
            for (int i = 0; i < names.length; i++) {
                int v = (mask >> (names.length - 1 - i)) & 1;
                env[(int) names[i]] = v;
                if (i > 0) row.append (" ");
                row.append (v.to_string ());
            }
            print ("%s : %d\n", row.str, new Evaluator (bexp, env).parse_or ());
        }
    }
    print ("\nThank you\n");
}
