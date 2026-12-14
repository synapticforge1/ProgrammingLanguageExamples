// Rosetta Code: Tree datastructures - https://rosettacode.org/wiki/Tree_datastructures
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// nest form: a name and a (possibly empty) list of child nodes
class Node {
  final String name;
  final List<Node> children = [];
  Node(this.name, [List<Node> kids = const []]) {
    children.addAll(kids);
  }

  bool same(Node o) =>
      name == o.name &&
      children.length == o.children.length &&
      [for (var i = 0; i < children.length; i++) children[i].same(o.children[i])].every((b) => b);
}

// indent form: an ordered list of (depth, name)
typedef Item = (int, String);

void toIndent(Node node, int depth, List<Item> flat) {
  flat.add((depth, node.name));
  for (final child in node.children) {
    toIndent(child, depth + 1, flat);
  }
}

// Consumes the items at this depth from pos[0] on, adding them (and their descendants) to parent.
void toNest(List<Item> flat, List<int> pos, int depth, Node parent) {
  while (pos[0] < flat.length && flat[pos[0]].$1 == depth) {
    final child = Node(flat[pos[0]].$2);
    pos[0]++;
    parent.children.add(child);
    toNest(flat, pos, depth + 1, child);
  }
}

// Python repr of a nest node: ('name', [child, ...])
String repr(Node n) => "('${n.name}', ${reprList(n.children)})";
String reprList(List<Node> kids) => '[${kids.map(repr).join(', ')}]';

// pprint with width 25: break what does not fit
String pp(Node n, int indent, int allow) {
  final r = repr(n);
  if (r.length <= 25 - indent - allow) return r;
  return "('${n.name}',\n${' ' * (indent + 1)}${ppList(n.children, indent + 1, allow + 1)})";
}

String ppList(List<Node> kids, int indent, int allow) {
  final r = reprList(kids);
  if (r.length <= 25 - indent - allow) return r;
  final parts = [
    for (var i = 0; i < kids.length; i++) pp(kids[i], indent + 1, i == kids.length - 1 ? allow + 1 : 1)
  ];
  return '[${parts.join(',\n' + ' ' * (indent + 1))}]';
}

String ppIndent(List<Item> flat) {
  final items = [for (final (d, name) in flat) "($d, '$name')"];
  final one = '[${items.join(', ')}]';
  return one.length <= 25 ? one : '[${items.join(',\n ')}]';
}

void main() {
  print('Start Nest format:');
  final nest = Node('RosettaCode', [
    Node('rocks', [Node('code'), Node('comparison'), Node('wiki')]),
    Node('mocks', [Node('trolling')]),
  ]);
  print(pp(nest, 0, 0));

  print('\n... To Indent format:');
  final asInd = <Item>[];
  toIndent(nest, 0, asInd);
  print(ppIndent(asInd));

  print('\n... To Nest format:');
  final root = Node(asInd[0].$2);
  toNest(asInd, [1], 1, root);
  print(pp(root, 0, 0));

  if (!nest.same(root)) {
    print('Whoops round-trip issues');
  }
}
