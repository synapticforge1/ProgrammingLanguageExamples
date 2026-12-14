// Rosetta Code: Singly-linked list/Element definition - https://rosettacode.org/wiki/Singly-linked_list/Element_definition
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
public class Main {
    static class Link<T> {
        Link<T> next;
        T data;
        Link(T a_data, Link<T> a_next) { next = a_next; data = a_data; }
    }

    static <T> void show(Link<T> p) {
        for (; p != null; p = p.next)
            System.out.print(p.data + (p.next != null ? " -> " : "\n"));
    }

    public static void main(String[] args) {
        Link<Integer> head = new Link<>(1, new Link<>(2, new Link<>(3, null)));
        show(head);
        head.next.data = 20;          // the data member is mutable
        show(head);
        head.next = head.next.next;   // so is the link: unlink the middle element
        show(head);
    }
}
