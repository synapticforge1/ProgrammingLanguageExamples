// Rosetta Code: Cartesian product of two or more lists - https://rosettacode.org/wiki/Cartesian_product_of_two_or_more_lists
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

// Vala does not support arrays of arrays, so each list is wrapped in a small class.
class IntList {
    public int[] v;
    public IntList (int[] v) {
        this.v = v;
    }
}

string show_list (IntList l) {
    var sb = new StringBuilder ("[");
    for (int i = 0; i < l.v.length; i++) {
        if (i > 0) sb.append (", ");
        sb.append (l.v[i].to_string ());
    }
    sb.append ("]");
    return sb.str;
}

List<IntList> cartesian_product (IntList[] lists) {
    var res = new List<IntList> ();
    if (lists.length == 0) return res;
    foreach (int i in lists[0].v) {
        res.append (new IntList ({ i }));
    }
    for (int k = 1; k < lists.length; k++) {
        var tmp = new List<IntList> ();
        foreach (unowned IntList r in res) {
            foreach (int el in lists[k].v) {
                int[] t = new int[r.v.length + 1];
                for (int m = 0; m < r.v.length; m++) t[m] = r.v[m];
                t[r.v.length] = el;
                tmp.append (new IntList (t));
            }
        }
        res = (owned) tmp;
    }
    return res;
}

void run_case (IntList[] c) {
    var left = new StringBuilder ();
    for (int i = 0; i < c.length; i++) {
        if (i > 0) left.append (" x ");
        left.append (show_list (c[i]));
    }
    print ("%s\n", left.str);
    var right = new StringBuilder ("[");
    bool first = true;
    foreach (unowned IntList t in cartesian_product (c)) {
        if (!first) right.append (", ");
        first = false;
        right.append (show_list (t));
    }
    right.append ("]");
    print ("%s\n\n", right.str);
}

void main () {
    var e = new IntList ({});
    run_case ({ new IntList ({ 1, 2 }), new IntList ({ 3, 4 }) });
    run_case ({ new IntList ({ 3, 4 }), new IntList ({ 1, 2 }) });
    run_case ({ new IntList ({ 1, 2 }), e });
    run_case ({ e, new IntList ({ 1, 2 }) });
    run_case ({ new IntList ({ 1776, 1789 }), new IntList ({ 7, 12 }), new IntList ({ 4, 14, 23 }), new IntList ({ 0, 1 }) });
    run_case ({ new IntList ({ 1, 2, 3 }), new IntList ({ 30 }), new IntList ({ 500, 100 }) });
    run_case ({ new IntList ({ 1, 2, 3 }), e, new IntList ({ 500, 100 }) });
}
