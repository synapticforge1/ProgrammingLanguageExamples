// Rosetta Code: Tree traversal - https://rosettacode.org/wiki/Tree_traversal
// Transliterated from main_java.java (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Node {
  final int value;
  final Node? left;
  final Node? right;

  Node(this.value, [this.left, this.right]);

  void preorder(void Function(int) visit) {
    visit(value);
    left?.preorder(visit);
    right?.preorder(visit);
  }

  void inorder(void Function(int) visit) {
    left?.inorder(visit);
    visit(value);
    right?.inorder(visit);
  }

  void postorder(void Function(int) visit) {
    left?.postorder(visit);
    right?.postorder(visit);
    visit(value);
  }

  // right, left, node
  void reversePreorder(void Function(int) visit) {
    right?.reversePreorder(visit);
    left?.reversePreorder(visit);
    visit(value);
  }

  void levelorder(void Function(int) visit) {
    final queue = <Node>[this];
    while (queue.isNotEmpty) {
      final next = queue.removeAt(0);
      visit(next.value);
      if (next.left != null) queue.add(next.left!);
      if (next.right != null) queue.add(next.right!);
    }
  }

  // level order, collected and read backwards
  void bottomUpOrder(void Function(int) visit) {
    final seen = <int>[];
    levelorder(seen.add);
    for (final v in seen.reversed) {
      visit(v);
    }
  }
}

void show(String label, Node tree, void Function(Node, void Function(int)) traverse) {
  final out = <int>[];
  traverse(tree, out.add);
  print('$label ${out.join(' ')}');
}

void main() {
  final tree = Node(
      1,
      Node(2, Node(4, Node(7)), Node(5)),
      Node(3, Node(6, Node(8), Node(9))));

  show('  preorder:', tree, (n, f) => n.preorder(f));
  show('   inorder:', tree, (n, f) => n.inorder(f));
  show(' postorder:', tree, (n, f) => n.postorder(f));
  show('levelorder:', tree, (n, f) => n.levelorder(f));
  print('');
  print('The generalisation of function dfs allows:');
  show('    reverse_preorder:', tree, (n, f) => n.reversePreorder(f));
  print('The generalisation of function ls allows:');
  show('     bottom_up_order:', tree, (n, f) => n.bottomUpOrder(f));
}
