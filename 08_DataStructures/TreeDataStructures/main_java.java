// Rosetta Code: Tree datastructures - https://rosettacode.org/wiki/Tree_datastructures
// Transliterated from main_py.py (the Rosetta Code Java solution works on dotted text, not the shared nest and indent structures). Task text: GFDL 1.3. See ATTRIBUTION.md.
import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;

public class Main {
    // nest form: a name and a (possibly empty) list of child nodes
    record Node(String name, List<Node> children) {
        Node(String name) { this(name, new ArrayList<>()); }

        Node add(Node child) { children.add(child); return this; }
    }

    // indent form: an ordered list of (depth, name)
    record Item(int depth, String name) {}

    static void toIndent(Node node, int depth, List<Item> flat) {
        flat.add(new Item(depth, node.name()));
        for (Node child : node.children()) toIndent(child, depth + 1, flat);
    }

    // Consumes the items at this depth from pos[0] on, adding them (and their descendants) to parent.
    static void toNest(List<Item> flat, int[] pos, int depth, Node parent) {
        while (pos[0] < flat.size() && flat.get(pos[0]).depth() == depth) {
            Node child = new Node(flat.get(pos[0]).name());
            pos[0]++;
            parent.add(child);
            toNest(flat, pos, depth + 1, child);
        }
    }

    // Python repr of a nest node: ('name', [child, ...])
    static String repr(Node n) {
        return "('" + n.name() + "', " + reprList(n.children()) + ")";
    }

    static String reprList(List<Node> kids) {
        return kids.stream().map(Main::repr).collect(Collectors.joining(", ", "[", "]"));
    }

    // pprint with width 25: break what does not fit
    static String pp(Node n, int indent, int allow) {
        String r = repr(n);
        if (r.length() <= 25 - indent - allow) return r;
        return "('" + n.name() + "',\n" + " ".repeat(indent + 1) + ppList(n.children(), indent + 1, allow + 1) + ")";
    }

    static String ppList(List<Node> kids, int indent, int allow) {
        String r = reprList(kids);
        if (r.length() <= 25 - indent - allow) return r;
        List<String> parts = new ArrayList<>();
        for (int i = 0; i < kids.size(); i++)
            parts.add(pp(kids.get(i), indent + 1, i == kids.size() - 1 ? allow + 1 : 1));
        return "[" + String.join(",\n" + " ".repeat(indent + 1), parts) + "]";
    }

    static String ppIndent(List<Item> flat) {
        List<String> items = flat.stream().map(it -> "(" + it.depth() + ", '" + it.name() + "')").toList();
        String one = "[" + String.join(", ", items) + "]";
        return one.length() <= 25 ? one : "[" + String.join(",\n ", items) + "]";
    }

    public static void main(String[] args) {
        System.out.println("Start Nest format:");
        Node nest = new Node("RosettaCode")
            .add(new Node("rocks").add(new Node("code")).add(new Node("comparison")).add(new Node("wiki")))
            .add(new Node("mocks").add(new Node("trolling")));
        System.out.println(pp(nest, 0, 0));

        System.out.println("\n... To Indent format:");
        List<Item> asInd = new ArrayList<>();
        toIndent(nest, 0, asInd);
        System.out.println(ppIndent(asInd));

        System.out.println("\n... To Nest format:");
        Node root = new Node(asInd.get(0).name());
        toNest(asInd, new int[] {1}, 1, root);
        System.out.println(pp(root, 0, 0));

        if (!nest.equals(root)) System.out.println("Whoops round-trip issues");
    }
}
