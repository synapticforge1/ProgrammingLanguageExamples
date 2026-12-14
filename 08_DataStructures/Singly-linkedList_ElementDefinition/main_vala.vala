// Rosetta Code: Singly-linked list/Element definition - https://rosettacode.org/wiki/Singly-linked_list/Element_definition
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Node {
    public int data;
    public Node? next;
    public Node(int data, Node? next = null) {
        this.data = data;
        this.next = next;
    }
}

void show(Node? head) {
    var sb = new StringBuilder();
    for (unowned Node? p = head; p != null; p = p.next) {
        sb.append_printf("%s%d", p == head ? "" : " -> ", p.data);
    }
    print("%s\n", sb.str);
}

void main() {
    var head = new Node(1, new Node(2, new Node(3)));
    show(head);
    head.next.data = 20;          // the data member is mutable
    show(head);
    head.next = head.next.next;   // so is the link: unlink the middle element
    show(head);
}
