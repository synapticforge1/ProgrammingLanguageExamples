// Rosetta Code: Tree traversal - https://rosettacode.org/wiki/Tree_traversal
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
function BinaryTree(value, left, right) {
    this.value = value;
    this.left = left;
    this.right = right;
}
BinaryTree.prototype.preorder  = function(f) {this.walk(f,['this','left','right'])}
BinaryTree.prototype.inorder   = function(f) {this.walk(f,['left','this','right'])}
BinaryTree.prototype.postorder = function(f) {this.walk(f,['left','right','this'])}
BinaryTree.prototype.reverse_preorder = function(f) {this.walk(f,['right','left','this'])}
BinaryTree.prototype.walk = function(func, order) {
    for (var i in order)
        switch (order[i]) {
            case "this": func(this.value); break;
            case "left": if (this.left) this.left.walk(func, order); break;
            case "right": if (this.right) this.right.walk(func, order); break;
        }
}
BinaryTree.prototype.levelorder = function(func) {
    var queue = [this];
    while (queue.length != 0) {
        var node = queue.shift();
        func(node.value);
        if (node.left) queue.push(node.left);
        if (node.right) queue.push(node.right);
    }
}
BinaryTree.prototype.bottom_up_order = function(func) {
    var seen = [];
    this.levelorder(function(v) { seen.push(v); });
    seen.reverse().forEach(func);
}

// convenience function for creating a binary tree
function createBinaryTreeFromArray(ary) {
    var left = null, right = null;
    if (ary[1]) left = createBinaryTreeFromArray(ary[1]);
    if (ary[2]) right = createBinaryTreeFromArray(ary[2]);
    return new BinaryTree(ary[0], left, right);
}

var tree = createBinaryTreeFromArray([1, [2, [4, [7]], [5]], [3, [6, [8],[9]]]]);

// the task's print function: collect a traversal and print it on one line
function show(label, traverse) {
    var out = [];
    traverse.call(tree, function(v) { out.push(v); });
    console.log(label + " " + out.join(" "));
}

show("  preorder:", tree.preorder);
show("   inorder:", tree.inorder);
show(" postorder:", tree.postorder);
show("levelorder:", tree.levelorder);
console.log("\nThe generalisation of function dfs allows:");
show("    reverse_preorder:", tree.reverse_preorder);
console.log("The generalisation of function ls allows:");
show("     bottom_up_order:", tree.bottom_up_order);
