// Rosetta Code: Singly-linked list/Traversal - https://rosettacode.org/wiki/Singly-linked_list/Traversal
// Transliterated from main_java.java (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Node<T> {
  T value;
  Node<T>? next;
  Node(this.value, [this.next]);
}

void main() {
  final list = Node<String>('big',
      Node<String>('fjords',
          Node<String>('vex', Node<String>('quick', Node<String>('waltz', Node<String>('nymph'))))));
  final parts = <String>[];
  for (Node<String>? current = list; current != null; current = current.next) {
    parts.add(current.value);
  }
  print(parts.join(' -> '));
}
