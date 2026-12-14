// Rosetta Code: Singly-linked list/Traversal - https://rosettacode.org/wiki/Singly-linked_list/Traversal
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Node {
    public string data;
    public Node? next;
    public Node(string data, Node? next = null) {
        this.data = data;
        this.next = next;
    }
}

void main() {
    var first = new Node("big", new Node("fjords", new Node("vex",
        new Node("quick", new Node("waltz", new Node("nymph"))))));
    var sb = new StringBuilder();
    for (unowned Node? p = first; p != null; p = p.next) {
        sb.append_printf("%s%s", p == first ? "" : " -> ", p.data);
    }
    print("%s\n", sb.str);
}
