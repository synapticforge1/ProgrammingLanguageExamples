// Rosetta Code: Singly-linked list/Element insertion - https://rosettacode.org/wiki/Singly-linked_list/Element_insertion
// Transliterated from main_java.java (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Node<T> {
  T data;
  Node<T>? next;
  Node(this.data, [this.next]);
}

void insertNode<T>(Node<T> anchorNode, Node<T> newNode) {
  newNode.next = anchorNode.next;
  anchorNode.next = newNode;
}

void show(Node<String>? p) {
  final parts = <String>[];
  for (; p != null; p = p.next) {
    parts.add(p.data);
  }
  print(parts.join(' -> '));
}

void main() {
  final b = Node<String>('B');
  final a = Node<String>('A', b);
  show(a);
  insertNode(a, Node<String>('C'));
  show(a);
  insertNode(b, Node<String>('D'));
  show(a);
}
