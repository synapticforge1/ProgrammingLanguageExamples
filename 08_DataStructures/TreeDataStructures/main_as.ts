// Rosetta Code: Tree datastructures - https://rosettacode.org/wiki/Tree_datastructures
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// nest form: a name and a (possibly empty) list of child nodes
class Node {
  children: Array<Node> = new Array<Node>();
  constructor(public name: string) {}
  add(child: Node): Node {
    this.children.push(child);
    return this;
  }
  same(o: Node): bool {
    if (this.name != o.name || this.children.length != o.children.length) return false;
    for (let i = 0; i < this.children.length; i++) {
      if (!this.children[i].same(o.children[i])) return false;
    }
    return true;
  }
}

// indent form: an ordered list of (depth, name)
class Item {
  constructor(public depth: i32, public name: string) {}
}

function toIndent(node: Node, depth: i32, flat: Array<Item>): void {
  flat.push(new Item(depth, node.name));
  for (let i = 0; i < node.children.length; i++) toIndent(node.children[i], depth + 1, flat);
}

// Consumes the items at this depth from pos[0] on, adding them (and their descendants) to parent.
function toNest(flat: Array<Item>, pos: Array<i32>, depth: i32, parent: Node): void {
  while (pos[0] < flat.length && flat[pos[0]].depth == depth) {
    const child = new Node(flat[pos[0]].name);
    pos[0] = pos[0] + 1;
    parent.add(child);
    toNest(flat, pos, depth + 1, child);
  }
}

function join(parts: Array<string>, sep: string): string {
  let s = "";
  for (let i = 0; i < parts.length; i++) {
    if (i > 0) s += sep;
    s += parts[i];
  }
  return s;
}

// Python repr of a nest node: ('name', [child, ...])
function repr(n: Node): string {
  return "('" + n.name + "', " + reprList(n.children) + ")";
}

function reprList(kids: Array<Node>): string {
  const parts = new Array<string>();
  for (let i = 0; i < kids.length; i++) parts.push(repr(kids[i]));
  return "[" + join(parts, ", ") + "]";
}

// pprint with width 25: break what does not fit
function pp(n: Node, indent: i32, allow: i32): string {
  const r = repr(n);
  if (r.length <= 25 - indent - allow) return r;
  return "('" + n.name + "',\n" + " ".repeat(indent + 1) + ppList(n.children, indent + 1, allow + 1) + ")";
}

function ppList(kids: Array<Node>, indent: i32, allow: i32): string {
  const r = reprList(kids);
  if (r.length <= 25 - indent - allow) return r;
  const parts = new Array<string>();
  for (let i = 0; i < kids.length; i++) {
    parts.push(pp(kids[i], indent + 1, i == kids.length - 1 ? allow + 1 : 1));
  }
  return "[" + join(parts, ",\n" + " ".repeat(indent + 1)) + "]";
}

function ppIndent(flat: Array<Item>): string {
  const items = new Array<string>();
  for (let i = 0; i < flat.length; i++) {
    items.push("(" + flat[i].depth.toString() + ", '" + flat[i].name + "')");
  }
  const one = "[" + join(items, ", ") + "]";
  return one.length <= 25 ? one : "[" + join(items, ",\n ") + "]";
}

console.log("Start Nest format:");
const nest = new Node("RosettaCode")
  .add(new Node("rocks").add(new Node("code")).add(new Node("comparison")).add(new Node("wiki")))
  .add(new Node("mocks").add(new Node("trolling")));
console.log(pp(nest, 0, 0));

console.log("\n... To Indent format:");
const asInd = new Array<Item>();
toIndent(nest, 0, asInd);
console.log(ppIndent(asInd));

console.log("\n... To Nest format:");
const root = new Node(asInd[0].name);
toNest(asInd, [1], 1, root);
console.log(pp(root, 0, 0));

if (!nest.same(root)) console.log("Whoops round-trip issues");
