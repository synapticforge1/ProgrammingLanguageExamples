// Rosetta Code: Runtime evaluation/In an environment - https://rosettacode.org/wiki/Runtime_evaluation/In_an_environment
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Vala has no built-in eval, so a small evaluator parses and evaluates the expression string at run time
// (integer literals, the variable x looked up in an environment, parentheses and the power operator **).
class Parser {
    private string s;
    private HashTable<string, int64?> env;
    private int pos = 0;

    public Parser (string s, HashTable<string, int64?> env) {
        this.s = s;
        this.env = env;
    }

    public int64 run () {
        int64 v = parse_power ();
        skip ();
        if (pos != s.length) {
            error ("trailing input");
        }
        return v;
    }

    private void skip () {
        while (pos < s.length && s[pos] == ' ') {
            pos++;
        }
    }

    private bool is_digit (char c) {
        return c >= '0' && c <= '9';
    }

    private bool is_alpha (char c) {
        return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_';
    }

    private int64 parse_atom () {
        skip ();
        if (pos < s.length && is_digit (s[pos])) {
            int64 v = 0;
            while (pos < s.length && is_digit (s[pos])) {
                v = v * 10 + (s[pos] - '0');
                pos++;
            }
            return v;
        }
        if (pos < s.length && is_alpha (s[pos])) {
            int start = pos;
            while (pos < s.length && (is_alpha (s[pos]) || is_digit (s[pos]))) {
                pos++;
            }
            int64? v = env.lookup (s.substring (start, pos - start));
            if (v == null) {
                error ("unbound name");
            }
            return v;
        }
        if (pos < s.length && s[pos] == '(') {
            pos++;
            int64 v = parse_power ();
            skip ();
            if (pos >= s.length || s[pos] != ')') {
                error ("expected )");
            }
            pos++;
            return v;
        }
        error ("syntax error");
    }

    // power := atom [ "**" power ]   (right associative)
    private int64 parse_power () {
        int64 base_value = parse_atom ();
        skip ();
        if (pos + 1 < s.length && s[pos] == '*' && s[pos + 1] == '*') {
            pos += 2;
            int64 e = parse_power ();
            int64 r = 1;
            for (int64 i = 0; i < e; i++) {
                r *= base_value;
            }
            return r;
        }
        return base_value;
    }
}

int64 eval_in (string code, HashTable<string, int64?> env) {
    return new Parser (code, env).run ();
}

int64 eval_with_x (string code, int64 a, int64 b) {
    var env_a = new HashTable<string, int64?> (str_hash, str_equal);
    env_a.insert ("x", a);
    var env_b = new HashTable<string, int64?> (str_hash, str_equal);
    env_b.insert ("x", b);
    return eval_in (code, env_b) - eval_in (code, env_a);
}

void main () {
    print ("%s\n", eval_with_x ("2 ** x", 3, 5).to_string ());
}
