// Rosetta Code: Parsing/RPN to infix conversion - https://rosettacode.org/wiki/Parsing/RPN_to_infix_conversion
// Transliterated from main_go.go (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
int op_prec (string tok) {
    switch (tok) {
    case "^": return 4;
    case "*":
    case "/": return 3;
    case "+":
    case "-": return 2;
    }
    return 0;
}

string parse_rpn (string e) {
    int[] precs = new int[32];
    string[] exprs = new string[32];
    string[] reps = new string[32];
    int n = 0;
    print ("TOKEN  STACK\n");
    foreach (unowned string tok in e.split (" ")) {
        int p = op_prec (tok);
        if (p != 0) {
            bool r_assoc = (tok == "^");
            n--;
            int rprec = precs[n];
            string rexpr = exprs[n];
            string l = exprs[n - 1];
            if (precs[n - 1] < p || (precs[n - 1] == p && r_assoc)) {
                l = "(" + l + ")";
            }
            string r = rexpr;
            if (rprec < p || (rprec == p && !r_assoc)) {
                r = "(" + r + ")";
            }
            reps[n - 1] = "Node(" + reps[n] + ",'" + tok + "'," + reps[n - 1] + ")";
            exprs[n - 1] = l + " " + tok + " " + r;
            precs[n - 1] = p;
        } else {
            precs[n] = 9;
            exprs[n] = tok;
            reps[n] = "'" + tok + "'";
            n++;
        }
        string line = "";
        for (int k = 0; k < n; k++) {
            line += (k > 0 ? ", " : "") + reps[k];
        }
        print ("%-7s[%s]\n", tok, line);
    }
    return exprs[0];
}

void main () {
    string[] tests = { "3 4 2 * 1 5 - 2 3 ^ ^ / +", "1 2 + 3 4 + ^ 5 6 + ^" };
    for (int i = 0; i < tests.length; i++) {
        if (i > 0) print ("\n");
        string result = parse_rpn (tests[i]);
        print ("Input:  %s\n", tests[i]);
        print ("Output: %s\n", result);
    }
}
