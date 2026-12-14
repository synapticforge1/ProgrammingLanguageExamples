// Rosetta Code: Tree traversal - https://rosettacode.org/wiki/Tree_traversal
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
data class Node(val v: Int, var left: Node? = null, var right: Node? = null) {
    override fun toString() = "$v"
}

fun preOrder(n: Node?) {
    n?.let {
        print("$n ")
        preOrder(n.left)
        preOrder(n.right)
    }
}

fun inorder(n: Node?) {
    n?.let {
        inorder(n.left)
        print("$n ")
        inorder(n.right)
    }
}

fun postOrder(n: Node?) {
    n?.let {
        postOrder(n.left)
        postOrder(n.right)
        print("$n ")
    }
}

// right, left, node
fun reversePreOrder(n: Node?) {
    n?.let {
        reversePreOrder(n.right)
        reversePreOrder(n.left)
        print("$n ")
    }
}

fun levelOrderList(n: Node?): List<Node> {
    val result = mutableListOf<Node>()
    n?.let {
        val queue = mutableListOf(n)
        while (queue.isNotEmpty()) {
            val node = queue.removeAt(0)
            result.add(node)
            node.left?.let { queue.add(it) }
            node.right?.let { queue.add(it) }
        }
    }
    return result
}

fun levelOrder(n: Node?) {
    for (node in levelOrderList(n)) print("$node ")
}

fun bottomUpOrder(n: Node?) {
    for (node in levelOrderList(n).reversed()) print("$node ")
}

inline fun exec(name: String, n: Node?, f: (Node?) -> Unit) {
    print(name)
    f(n)
    println()
}

fun main(args: Array<String>) {
    val nodes = Array(10) { Node(it) }

    nodes[1].left = nodes[2]
    nodes[1].right = nodes[3]

    nodes[2].left = nodes[4]
    nodes[2].right = nodes[5]

    nodes[4].left = nodes[7]

    nodes[3].left = nodes[6]

    nodes[6].left = nodes[8]
    nodes[6].right = nodes[9]

    exec("  preorder: ", nodes[1], ::preOrder)
    exec("   inorder: ", nodes[1], ::inorder)
    exec(" postorder: ", nodes[1], ::postOrder)
    exec("levelorder: ", nodes[1], ::levelOrder)
    println()
    println("The generalisation of function dfs allows:")
    exec("    reverse_preorder: ", nodes[1], ::reversePreOrder)
    println("The generalisation of function ls allows:")
    exec("     bottom_up_order: ", nodes[1], ::bottomUpOrder)
}
