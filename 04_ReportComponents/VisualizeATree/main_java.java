// Rosetta Code: Visualize a tree - https://rosettacode.org/wiki/Visualize_a_tree
// Adapted from the Rosetta Code Java solution (GFDL 1.3): its recursive display now prints the shared pprint layout of the shared test data. See ATTRIBUTION.md.
import java.util.List;

public class Main {
    public static void main(String[] args) {
        Node[] trees = {
            t(l(1), l(2), l(3), l(4), l(5), l(6), l(7), l(8)),
            t(l(1), t(t(l(2), l(3)), t(l(4), t(l(5), t(t(l(6), l(7)), l(8)))))),
            t(t(t(t(l(1), l(2)), l(3)), l(4)), l(5), l(6), l(7), l(8)),
        };
        for (Node tree : trees) {
            System.out.println("\nTree " + tree + " can be pprint'd as:");
            StringBuilder sb = new StringBuilder();
            tree.display(sb, 0);
            System.out.println(sb);
        }
    }

    static Node l(int v) { return new Node(v, List.of()); }
    static Node t(Node... kids) { return new Node(0, List.of(kids)); }
}

class Node {
    private final int key;
    private final List<Node> kids;  // empty for a leaf

    Node(int k, List<Node> kids) {
        key = k;
        this.kids = kids;
    }

    @Override
    public String toString() {
        if (kids.isEmpty())
            return String.valueOf(key);
        StringBuilder sb = new StringBuilder("(");
        for (int i = 0; i < kids.size(); i++) {
            if (i > 0) sb.append(", ");
            sb.append(kids.get(i));
        }
        return sb.append(')').toString();
    }

    void display(StringBuilder sb, int indent) {
        if (kids.isEmpty()) {
            sb.append(key);
            return;
        }
        sb.append('(');
        for (int i = 0; i < kids.size(); i++) {
            if (i > 0) sb.append(",\n").append(" ".repeat(indent + 1));
            kids.get(i).display(sb, indent + 1);
        }
        sb.append(')');
    }
}
