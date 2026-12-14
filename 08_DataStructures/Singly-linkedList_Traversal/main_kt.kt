// Rosetta Code: Singly-linked list/Traversal - https://rosettacode.org/wiki/Singly-linked_list/Traversal
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
class Node<T>(var value: T, var next: Node<T>? = null)

fun main() {
    val head = Node("big", Node("fjords", Node("vex", Node("quick", Node("waltz", Node("nymph"))))))

    // classic traversal:
    val sb = StringBuilder()
    var node: Node<String>? = head
    while (node != null) {
        if (sb.isNotEmpty()) sb.append(" -> ")
        sb.append(node.value)
        node = node.next
    }
    println(sb)
}
