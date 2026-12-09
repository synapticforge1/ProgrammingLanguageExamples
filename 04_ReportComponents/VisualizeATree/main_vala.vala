// Rosetta Code: Visualize a tree - https://rosettacode.org/wiki/Visualize_a_tree
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Node : Object {
    public int value;
    public Node[] kids;  // empty for a leaf

    public Node (int value, Node[] kids) {
        this.value = value;
        this.kids = kids;
    }

    public string flat () {
        if (kids.length == 0)
            return value.to_string ();
        var sb = new StringBuilder ("(");
        for (int i = 0; i < kids.length; i++) {
            if (i > 0) sb.append (", ");
            sb.append (kids[i].flat ());
        }
        sb.append (")");
        return sb.str;
    }

    // A tuple prints "(", its elements one per line at one column further in, and ")".
    public string pprint (int indent) {
        if (kids.length == 0)
            return value.to_string ();
        var sb = new StringBuilder ("(");
        for (int i = 0; i < kids.length; i++) {
            if (i > 0) sb.append (",\n").append (string.nfill (indent + 1, ' '));
            sb.append (kids[i].pprint (indent + 1));
        }
        sb.append (")");
        return sb.str;
    }
}

Node l (int v) {
    return new Node (v, {});
}

Node t (Node[] kids) {
    return new Node (0, kids);
}

void main () {
    Node[] trees = {
        t ({ l (1), l (2), l (3), l (4), l (5), l (6), l (7), l (8) }),
        t ({ l (1), t ({ t ({ l (2), l (3) }), t ({ l (4), t ({ l (5), t ({ t ({ l (6), l (7) }), l (8) }) }) }) }) }),
        t ({ t ({ t ({ t ({ l (1), l (2) }), l (3) }), l (4) }), l (5), l (6), l (7), l (8) })
    };
    foreach (var tree in trees) {
        print ("\nTree %s can be pprint'd as:\n", tree.flat ());
        print ("%s\n", tree.pprint (0));
    }
}
