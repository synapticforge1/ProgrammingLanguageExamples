// Rosetta Code: Tree traversal - https://rosettacode.org/wiki/Tree_traversal
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
class TreeNode<T> {
    let value: T
    let left: TreeNode?
    let right: TreeNode?

    init(value: T, left: TreeNode? = nil, right: TreeNode? = nil) {
        self.value = value
        self.left = left
        self.right = right
    }

    func preOrder(function: (T) -> Void) {
        function(value)
        if left != nil {
            left!.preOrder(function: function)
        }
        if right != nil {
            right!.preOrder(function: function)
        }
    }

    func inOrder(function: (T) -> Void) {
        if left != nil {
            left!.inOrder(function: function)
        }
        function(value)
        if right != nil {
            right!.inOrder(function: function)
        }
    }

    func postOrder(function: (T) -> Void) {
        if left != nil {
            left!.postOrder(function: function)
        }
        if right != nil {
            right!.postOrder(function: function)
        }
        function(value)
    }

    // right, left, node
    func reversePreOrder(function: (T) -> Void) {
        if right != nil {
            right!.reversePreOrder(function: function)
        }
        if left != nil {
            left!.reversePreOrder(function: function)
        }
        function(value)
    }

    func levelOrder(function: (T) -> Void) {
        var queue: [TreeNode] = []
        queue.append(self)
        while queue.count > 0 {
            let node = queue.removeFirst()
            function(node.value)
            if node.left != nil {
                queue.append(node.left!)
            }
            if node.right != nil {
                queue.append(node.right!)
            }
        }
    }

    // level order, collected and read backwards
    func bottomUpOrder(function: (T) -> Void) {
        var seen: [T] = []
        levelOrder { seen.append($0) }
        for v in seen.reversed() {
            function(v)
        }
    }
}

typealias Node = TreeNode<Int>

let n = Node(value: 1,
             left: Node(value: 2,
                        left: Node(value: 4,
                                   left: Node(value: 7)),
                        right: Node(value: 5)),
             right: Node(value: 3,
                         left: Node(value: 6,
                                    left: Node(value: 8),
                                    right: Node(value: 9))))

let fn = { print($0, terminator: " ") }

print("  preorder: ", terminator: "")
n.preOrder(function: fn)
print()

print("   inorder: ", terminator: "")
n.inOrder(function: fn)
print()

print(" postorder: ", terminator: "")
n.postOrder(function: fn)
print()

print("levelorder: ", terminator: "")
n.levelOrder(function: fn)
print()

print()
print("The generalisation of function dfs allows:")
print("    reverse_preorder: ", terminator: "")
n.reversePreOrder(function: fn)
print()

print("The generalisation of function ls allows:")
print("     bottom_up_order: ", terminator: "")
n.bottomUpOrder(function: fn)
print()
