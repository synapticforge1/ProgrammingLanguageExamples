// Rosetta Code: S-expressions - https://rosettacode.org/wiki/S-expressions
// Transliterated from main_py.py (Rosetta Code has no Vala solution); the tokenizer is written by hand instead of with a regex. Task text: GFDL 1.3. See ATTRIBUTION.md.
// A parsed value: a list (items), a string (text) or a number (text holds its printed form).
class Sexp {
    public bool is_list = false;
    public bool is_num = false;
    public string text = "";
    public GenericArray<Sexp> items = new GenericArray<Sexp> ();
}

bool is_space (char c) {
    return c == ' ' || (c >= 9 && c <= 13);
}

bool is_digit (char c) {
    return c >= '0' && c <= '9';
}

// -?\d+(\.\d+)?
bool is_number (string t) {
    int i = 0;
    int n = t.length;
    if (i < n && t[i] == '-') i++;
    int d0 = i;
    while (i < n && is_digit (t[i])) i++;
    if (i == d0) return false;
    if (i == n) return true;
    if (t[i] != '.') return false;
    i++;
    int d1 = i;
    while (i < n && is_digit (t[i])) i++;
    return i > d1 && i == n;
}

Sexp parse_sexp (string s) {
    var stack = new GenericArray<Sexp> ();
    var cur = new Sexp ();
    cur.is_list = true;
    int i = 0;
    int n = s.length;
    while (i < n) {
        char c = s[i];
        if (is_space (c)) {
            i++;
        } else if (c == '(') {
            stack.add (cur);
            cur = new Sexp ();
            cur.is_list = true;
            i++;
        } else if (c == ')') {
            assert (stack.length > 0);
            var tmpout = cur;
            cur = stack[stack.length - 1];
            stack.remove_index (stack.length - 1);
            cur.items.add (tmpout);
            i++;
        } else if (c == '"' && s.index_of_char ('"', i + 1) >= 0) {
            int close = s.index_of_char ('"', i + 1);
            var e = new Sexp ();
            e.text = s.substring (i + 1, close - i - 1);
            cur.items.add (e);
            i = close + 1;
        } else {
            int j = i;
            while (j < n && !is_space (s[j]) && s[j] != '(' && s[j] != ')') j++;
            string tok = s.substring (i, j - i);
            var e = new Sexp ();
            if (is_number (tok)) {
                double v = double.parse (tok);
                e.is_num = true;
                e.text = (v == (double) ((int64) v)) ? ((int64) v).to_string () : v.to_string ();
            } else {
                e.text = tok;
            }
            cur.items.add (e);
            i = j;
        }
    }
    assert (stack.length == 0);
    return cur.items[0];
}

// The parsed list as Python prints it: strings in single quotes, numbers bare.
string repr_sexp (Sexp e) {
    if (e.is_list) {
        var sb = new StringBuilder ("[");
        for (int k = 0; k < e.items.length; k++) {
            if (k > 0) sb.append (", ");
            sb.append (repr_sexp (e.items[k]));
        }
        sb.append ("]");
        return sb.str;
    }
    return e.is_num ? e.text : "'" + e.text + "'";
}

string print_sexp (Sexp e) {
    if (e.is_list) {
        var sb = new StringBuilder ("(");
        for (int k = 0; k < e.items.length; k++) {
            if (k > 0) sb.append (" ");
            sb.append (print_sexp (e.items[k]));
        }
        sb.append (")");
        return sb.str;
    }
    if (!e.is_num) {
        for (int k = 0; k < e.text.length; k++) {
            char c = e.text[k];
            if (is_space (c) || c == '(' || c == ')') return "\"" + e.text + "\"";
        }
    }
    return e.text;
}

void main () {
    string sexp = " ( ( data \"quoted data\" 123 4.5)\n         (data (123 (4.5) \"(more\" \"data)\")))";

    print ("Input S-expression: '%s'\n", sexp.replace ("\n", "\\n"));
    var parsed = parse_sexp (sexp);
    print ("\nParsed to Python: %s\n", repr_sexp (parsed));
    print ("\nThen back to: '%s'\n", print_sexp (parsed));
}
