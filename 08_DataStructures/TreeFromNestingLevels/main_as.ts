// Rosetta Code: Tree from nesting levels - https://rosettacode.org/wiki/Tree_from_nesting_levels
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Python's pprint (width 9) is reproduced by format(). Output only (WASI stdout); no data files, no threads.
class Node {
  leaf: bool;
  val: i32;
  kids: Array<Node> = [];
  constructor(leaf: bool, val: i32) {
    this.leaf = leaf;
    this.val = val;
  }
}

class Result {
  index: i32;
  node: Node;
  constructor(index: i32, node: Node) {
    this.index = index;
    this.node = node;
  }
}

// Python's to_tree: returns the index reached and the list built.
function toTree(x: Array<i32>, start: i32, depth: i32): Result {
  let index = start;
  const soFar = new Node(false, 0);
  while (index < x.length) {
    const thisOne = x[index];
    if (thisOne == depth) {
      soFar.kids.push(new Node(true, thisOne));
    } else if (thisOne > depth) {
      const r = toTree(x, index, depth + 1);
      index = r.index;
      soFar.kids.push(r.node);
    } else {
      index -= 1;
      break;
    }
    index += 1;
  }
  return new Result(index, soFar);
}

function repr(n: Node): string {
  if (n.leaf) return n.val.toString();
  const parts = new Array<string>();
  for (let i = 0; i < n.kids.length; i++) parts.push(repr(n.kids[i]));
  return "[" + parts.join(", ") + "]";
}

// pprint's _format with width 9
function format(n: Node, indent: i32, allow: i32): string {
  const r = repr(n);
  if (n.leaf || n.kids.length == 0 || r.length <= 9 - indent - allow) return r;
  const parts = new Array<string>();
  for (let i = 0; i < n.kids.length; i++) {
    parts.push(format(n.kids[i], indent + 1, i == n.kids.length - 1 ? allow + 1 : 1));
  }
  return "[" + parts.join(",\n" + " ".repeat(indent + 1)) + "]";
}

// Replace each newline with a newline and four spaces.
function indentLines(s: string): string {
  let out = "";
  for (let i = 0; i < s.length; i++) {
    const c = s.charAt(i);
    out += c == "\n" ? "\n    " : c;
  }
  return out;
}

function show(flat: Array<i32>): void {
  const flatNode = new Node(false, 0);
  for (let i = 0; i < flat.length; i++) flatNode.kids.push(new Node(true, flat[i]));
  const nest = toTree(flat, 0, 1).node;
  console.log(repr(flatNode) + " NESTS TO: " + repr(nest));
  console.log(" OR " + indentLines(format(nest, 0, 0)) + "\n");
}

show([]);
show([1, 2, 4]);
show([3, 1, 3, 1]);
show([1, 2, 3, 1]);
show([3, 2, 1, 3]);
show([3, 3, 3, 1, 1, 3, 3, 3]);
