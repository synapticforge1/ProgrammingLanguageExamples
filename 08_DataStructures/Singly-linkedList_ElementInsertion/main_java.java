// Rosetta Code: Singly-linked list/Element insertion - https://rosettacode.org/wiki/Singly-linked_list/Element_insertion
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
public class Main {
    static class Node<T> {
        Node<T> next;
        T data;
        Node(T data, Node<T> next) { this.data = data; this.next = next; }
    }

    static <T> void insertNode(Node<T> anchor_node, Node<T> new_node) {
        new_node.next = anchor_node.next;
        anchor_node.next = new_node;
    }

    static <T> void show(Node<T> p) {
        for (; p != null; p = p.next)
            System.out.print(p.data + (p.next != null ? " -> " : "\n"));
    }

    public static void main(String[] args) {
        Node<Character> a = new Node<>('A', new Node<>('B', null));
        Node<Character> b = a.next;
        show(a);
        insertNode(a, new Node<>('C', null));
        show(a);
        insertNode(b, new Node<>('D', null));
        show(a);
    }
}
