// Rosetta Code: Parsing/Shunting-yard algorithm - https://rosettacode.org/wiki/Parsing/Shunting-yard_algorithm
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Shunting : Object {
    // the steps, five cells per row: token, action, RPN output, operator stack, notes
    public string[] cells = {};
    string[] outq = {};
    string[] stack = {};

    static bool is_op (string t) {
        return t == "^" || t == "*" || t == "/" || t == "+" || t == "-" || t == "(" || t == ")";
    }

    static int prec (string t) {
        switch (t) {
            case "^": return 4;
            case "*": case "/": return 3;
            case "+": case "-": return 2;
            case "(": return 9;
            default: return 0;
        }
    }

    static bool right_assoc (string t) {
        return t == "^";
    }

    void row (string v, string action, string note) {
        cells += v;
        cells += action;
        cells += string.joinv (" ", outq);
        cells += string.joinv (" ", stack);
        cells += note;
    }

    string pop_stack () {
        string t = stack[stack.length - 1];
        stack.resize (stack.length - 1);
        return t;
    }

    public string run (string infix) {
        foreach (unowned string token in infix.strip ().split (" ")) {
            if (token == "") continue;
            if (!is_op (token)) {
                outq += token;
                row (token, "Add number to output", "");
                continue;
            }
            int p1 = prec (token);
            bool r1 = right_assoc (token);
            string v = token;
            string note = "Pop ops from stack to output";
            while (stack.length > 0) {
                string t2 = stack[stack.length - 1];
                int p2 = prec (t2);
                if (!((!r1 && p1 <= p2) || (r1 && p1 < p2))) break;
                if (token != ")" && t2 == "(") break;
                pop_stack ();
                if (t2 != "(") {
                    outq += t2;
                    row (v, "(Pop op)", note);
                    v = "";
                    note = "";
                } else {
                    row (v, "(Pop & discard \"(\")", note);
                    break;
                }
            }
            if (token != ")") {
                stack += token;
                row (v, "Push op token to stack", "");
            } else {
                row (v, "Discard \")\"", "");
            }
        }
        string note = "Drain stack to output";
        while (stack.length > 0) {
            outq += pop_stack ();
            row ("", "(Pop op)", note);
            note = "";
        }
        return string.joinv (" ", outq);
    }
}

void main () {
    string infix = "3 + 4 * 2 / ( 1 - 5 ) ^ 2 ^ 3";
    print ("For infix expression: '%s'\n\n", infix);
    var sy = new Shunting ();
    string rpn = sy.run (infix);

    string[] head = { "TOKEN", "ACTION", "RPN OUTPUT", "OP STACK", "NOTES" };
    int[] widths = new int[5];
    for (int i = 0; i < 5; i++) widths[i] = head[i].length;
    int rows = sy.cells.length / 5;
    for (int r = 0; r < rows; r++)
        for (int i = 0; i < 5; i++)
            if (sy.cells[r * 5 + i].length > widths[i]) widths[i] = sy.cells[r * 5 + i].length;

    var line = new StringBuilder ();
    for (int i = 0; i < 5; i++) {
        int pad = widths[i] - head[i].length;
        if (i > 0) line.append (" ");
        line.append (string.nfill (pad / 2, ' '));
        line.append (head[i]);
        line.append (string.nfill (pad - pad / 2, ' '));
    }
    print ("%s\n", line.str);
    for (int r = 0; r < rows; r++) {
        line = new StringBuilder ();
        for (int i = 0; i < 5; i++) {
            string c = sy.cells[r * 5 + i];
            if (i > 0) line.append (" ");
            line.append (c);
            line.append (string.nfill (widths[i] - c.length, ' '));
        }
        print ("%s\n", line.str);
    }
    print ("\n The final output RPN is: '%s'\n", rpn);
}
