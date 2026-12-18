// Rosetta Code: XML/DOM serialization - https://rosettacode.org/wiki/XML/DOM_serialization
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Dart's standard library has no XML package, so a small hand-written DOM and serializer are used.

// A minimal DOM: an element has a name, text and child elements.
class Node {
  final String name;
  final String text;
  final List<Node> children = [];
  Node(this.name, [this.text = '']);
  void appendChild(Node c) => children.add(c);
}

// Pretty-print like Python's minidom: text-only elements stay on one line.
void serialize(Node n, int depth, List<String> lines) {
  final pad = ' ' * (4 * depth);
  if (n.children.isEmpty) {
    lines.add('$pad<${n.name}>${n.text}</${n.name}>');
    return;
  }
  lines.add('$pad<${n.name}>');
  for (final c in n.children) {
    serialize(c, depth + 1, lines);
  }
  lines.add('$pad</${n.name}>');
}

void main() {
  final root = Node('root');
  root.appendChild(Node('element', 'Some text here'));
  final lines = <String>[];
  serialize(root, 0, lines);
  print('<?xml version="1.0" ?>');
  for (final l in lines) {
    print(l);
  }
}
