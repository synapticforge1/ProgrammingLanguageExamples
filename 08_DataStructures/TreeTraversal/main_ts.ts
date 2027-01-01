// Rosetta Code: Tree traversal - https://rosettacode.org/wiki/Tree_traversal
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), rewritten in TypeScript (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D17): the file was a placeholder holding the Ackermann C code; replaced with a Tree traversal example.
class BinaryTree {
  value: number;
  left: BinaryTree | null;
  right: BinaryTree | null;

  constructor(
    value: number,
    left: BinaryTree | null = null,
    right: BinaryTree | null = null,
  ) {
    this.value = value;
    this.left = left;
    this.right = right;
  }

  preorder(f: (v: number) => void): void { this.walk(f, ["this", "left", "right"]); }
  inorder(f: (v: number) => void): void { this.walk(f, ["left", "this", "right"]); }
  postorder(f: (v: number) => void): void { this.walk(f, ["left", "right", "this"]); }
  reverse_preorder(f: (v: number) => void): void { this.walk(f, ["right", "left", "this"]); }

  walk(func: (v: number) => void, order: string[]): void {
    for (const step of order) {
      switch (step) {
        case "this": func(this.value); break;
        case "left": if (this.left) this.left.walk(func, order); break;
        case "right": if (this.right) this.right.walk(func, order); break;
      }
    }
  }

  levelorder(func: (v: number) => void): void {
    const queue: BinaryTree[] = [this];
    while (queue.length !== 0) {
      const node = queue.shift()!;
      func(node.value);
      if (node.left) queue.push(node.left);
      if (node.right) queue.push(node.right);
    }
  }

  // level order, collected and read backwards
  bottom_up_order(func: (v: number) => void): void {
    const seen: number[] = [];
    this.levelorder((v) => seen.push(v));
    seen.reverse().forEach(func);
  }
}

function tree(value: number, left: BinaryTree | null = null, right: BinaryTree | null = null): BinaryTree {
  return new BinaryTree(value, left, right);
}

const root = tree(1,
  tree(2, tree(4, tree(7)), tree(5)),
  tree(3, tree(6, tree(8), tree(9))));

function show(label: string, traverse: (this: BinaryTree, f: (v: number) => void) => void): void {
  const out: number[] = [];
  traverse.call(root, (v) => out.push(v));
  console.log(label + " " + out.join(" "));
}

show("  preorder:", root.preorder);
show("   inorder:", root.inorder);
show(" postorder:", root.postorder);
show("levelorder:", root.levelorder);
console.log("\nThe generalisation of function dfs allows:");
show("    reverse_preorder:", root.reverse_preorder);
console.log("The generalisation of function ls allows:");
show("     bottom_up_order:", root.bottom_up_order);
