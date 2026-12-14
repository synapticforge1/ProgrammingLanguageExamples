// Rosetta Code: Singly-linked list/Element insertion - https://rosettacode.org/wiki/Singly-linked_list/Element_insertion
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Node {
    public string data;
    public Node? next;
    public Node(string data, Node? next = null) {
        this.data = data;
        this.next = next;
    }
}

void insert_after(Node anchor, Node fresh) {
    fresh.next = anchor.next;
    anchor.next = fresh;
}

void show(Node? head) {
    var sb = new StringBuilder();
    for (unowned Node? p = head; p != null; p = p.next) {
        sb.append_printf("%s%s", p == head ? "" : " -> ", p.data);
    }
    print("%s\n", sb.str);
}

void main() {
    var b = new Node("B");
    var a = new Node("A", b);
    show(a);
    insert_after(a, new Node("C"));
    show(a);
    insert_after(b, new Node("D"));
    show(a);
}
