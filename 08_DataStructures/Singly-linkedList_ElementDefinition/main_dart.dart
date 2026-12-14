// Rosetta Code: Singly-linked list/Element definition - https://rosettacode.org/wiki/Singly-linked_list/Element_definition
// Transliterated from main_java.java (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Node<T> {
  T data;
  Node<T>? next;
  Node(this.data, [this.next]);
}

void show(Node<int>? p) {
  final parts = <String>[];
  for (; p != null; p = p.next) {
    parts.add('${p.data}');
  }
  print(parts.join(' -> '));
}

void main() {
  final head = Node<int>(1, Node<int>(2, Node<int>(3)));
  show(head);
  head.next!.data = 20; // the data member is mutable
  show(head);
  head.next = head.next!.next; // so is the link: unlink the middle element
  show(head);
}
