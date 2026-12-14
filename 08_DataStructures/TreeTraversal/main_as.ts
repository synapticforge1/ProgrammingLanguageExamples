// Rosetta Code: Tree traversal - https://rosettacode.org/wiki/Tree_traversal
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// No data files, so no WASI calls are needed beyond console output.
class BinaryTree {
  value: i32;
  left: BinaryTree | null;
  right: BinaryTree | null;

  constructor(value: i32, left: BinaryTree | null = null, right: BinaryTree | null = null) {
    this.value = value;
    this.left = left;
    this.right = right;
  }
}

// AssemblyScript has no closures over locals: traversals append to this global list.
let seen: Array<i32> = [];

function preorder(n: BinaryTree | null): void {
  if (n == null) return;
  seen.push(n.value);
  preorder(n.left);
  preorder(n.right);
}

function inorder(n: BinaryTree | null): void {
  if (n == null) return;
  inorder(n.left);
  seen.push(n.value);
  inorder(n.right);
}

function postorder(n: BinaryTree | null): void {
  if (n == null) return;
  postorder(n.left);
  postorder(n.right);
  seen.push(n.value);
}

// right, left, node
function reversePreorder(n: BinaryTree | null): void {
  if (n == null) return;
  reversePreorder(n.right);
  reversePreorder(n.left);
  seen.push(n.value);
}

function levelorder(root: BinaryTree): void {
  const queue: Array<BinaryTree> = [root];
  while (queue.length != 0) {
    const node = queue.shift();
    seen.push(node.value);
    const l = node.left;
    const r = node.right;
    if (l != null) queue.push(l);
    if (r != null) queue.push(r);
  }
}

// level order, read backwards
function bottomUpOrder(root: BinaryTree): void {
  levelorder(root);
  seen.reverse();
}

function show(label: string): void {
  let line = label;
  for (let i = 0; i < seen.length; i++) {
    line += " " + seen[i].toString();
  }
  console.log(line);
  seen = [];
}

const tree = new BinaryTree(1,
  new BinaryTree(2, new BinaryTree(4, new BinaryTree(7)), new BinaryTree(5)),
  new BinaryTree(3, new BinaryTree(6, new BinaryTree(8), new BinaryTree(9))));

preorder(tree);
show("  preorder:");
inorder(tree);
show("   inorder:");
postorder(tree);
show(" postorder:");
levelorder(tree);
show("levelorder:");
console.log("");
console.log("The generalisation of function dfs allows:");
reversePreorder(tree);
show("    reverse_preorder:");
console.log("The generalisation of function ls allows:");
bottomUpOrder(tree);
show("     bottom_up_order:");
