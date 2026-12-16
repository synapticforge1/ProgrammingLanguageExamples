// Rosetta Code: Arithmetic evaluation - https://rosettacode.org/wiki/Arithmetic_evaluation
// Transliterated from main_py.py (Rosetta Code has no Vala solution; the ^ operator is left out). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Node {
    public char op;          // 'n' for a number leaf
    public double value;
    public Node? left;
    public Node? right;

    public Node (char op, double value, Node? left, Node? right) {
        this.op = op;
        this.value = value;
        this.left = left;
        this.right = right;
    }

    public double eval () {
        if (op == 'n') return value;
        double a = left.eval ();
        double b = right.eval ();
        switch (op) {
        case '+': return a + b;
        case '-': return a - b;
        case '*': return a * b;
        default: return a / b;
        }
    }
}

// precedence used when comparing with the operator on the stack (index 1 of main_py's tuple)
int stack_prec (char op) {
    return op == '(' ? 0 : (op == '+' || op == '-') ? 2 : 3;
}

// precedence an arriving operator reduces against (index 2 of main_py's tuple)
int arrive_prec (char op) {
    return op == '(' ? 8 : (op == '+' || op == '-') ? 2 : 3;
}

class Yaccer {
    char[] operstak = new char[64];
    int nops = 0;
    GLib.GenericArray<Node> nodestak = new GLib.GenericArray<Node> ();
    bool expect_value = true; // state1 (a value or open paren) versus state2 (an operator or close paren)

    public void v (string val_strg) {
        if (!expect_value) { syntax_err (val_strg); return; }
        nodestak.add (new Node ('n', double.parse (val_strg), null, null));
        expect_value = false;
    }

    public void o (char operchar) {
        if (expect_value) { syntax_err (operchar.to_string ()); return; }
        redeuce (arrive_prec (operchar));
        operstak[nops++] = operchar;
        expect_value = true;
    }

    public void po (char operchar) {
        if (!expect_value) { syntax_err (operchar.to_string ()); return; }
        redeuce (arrive_prec (operchar));
        operstak[nops++] = operchar;
        expect_value = true;
    }

    void syntax_err (string c) {
        print ("parse error - near operator \"%s\"\n", c);
    }

    public void pc (char operchar) {
        if (expect_value) { syntax_err (operchar.to_string ()); return; }
        redeuce (1);
        if (nops > 0) {
            nops--;          // pop off open parenthesis
        } else {
            print ("Error - no open parenthesis matches close parens.\n");
        }
        expect_value = false;
    }

    public Node end () {
        redeuce (0);
        Node n = nodestak[nodestak.length - 1];
        nodestak.remove_index (nodestak.length - 1);
        return n;
    }

    void redeuce (int precidence) {
        while (nops > 0) {
            char tail_oper = operstak[nops - 1];
            if (stack_prec (tail_oper) < precidence) break;
            nops--;
            Node vrgt = nodestak[nodestak.length - 1];
            Node vlft = nodestak[nodestak.length - 2];
            nodestak.remove_index (nodestak.length - 1);
            nodestak.remove_index (nodestak.length - 1);
            nodestak.add (new Node (tail_oper, 0, vlft, vrgt));
        }
    }
}

Node lex (string exprssn, Yaccer p) {
    int bgn = -1;
    int cp = -1;
    for (int i = 0; i < exprssn.length; i++) {
        char c = (char) exprssn[i];
        cp += 1;
        if (c == '+' || c == '-' || c == '/' || c == '*' || c == '(' || c == ')') {
            if (bgn >= 0) {
                p.v (exprssn.substring (bgn, cp - bgn));
                bgn = -1;
            }
            if (c == '(') p.po (c);
            else if (c == ')') p.pc (c);
            else p.o (c);
        } else if (c == ' ' || c == '\t') {
            if (bgn >= 0) {
                p.v (exprssn.substring (bgn, cp - bgn));
                bgn = -1;
            }
        } else if (c >= '0' && c <= '9') {
            if (bgn < 0) bgn = cp;
        } else {
            print ("Invalid character in expression\n");
            if (bgn >= 0) {
                p.v (exprssn.substring (bgn, cp - bgn));
                bgn = -1;
            }
        }
    }
    if (bgn >= 0) {
        p.v (exprssn.substring (bgn, cp + 1 - bgn));
        bgn = -1;
    }
    return p.end ();
}

string fmt (double x) {
    if (x == (double) ((int64) x)) return ((int64) x).to_string (); // no Math.floor: it would need -lm
    return x.to_string ();
}

void main () {
    string expr = "(1+3)*7";
    Node ast_tree = lex (expr, new Yaccer ());
    print ("%s = %s\n", expr, fmt (ast_tree.eval ()));
}
