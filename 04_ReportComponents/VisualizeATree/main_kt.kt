// Rosetta Code: Visualize a tree - https://rosettacode.org/wiki/Visualize_a_tree
// Adapted from the Rosetta Code Kotlin solution (GFDL 1.3): its stem list now carries the indent, and the tree is the shared test data. See ATTRIBUTION.md.
class Stem(var str: String? = null, var next: Stem? = null)

class Node(val value: Int = 0, val kids: List<Node> = emptyList())

fun l(v: Int) = Node(v)
fun t(vararg k: Node) = Node(0, k.toList())

fun flat(n: Node): String =
    if (n.kids.isEmpty()) n.value.toString() else n.kids.joinToString(", ", "(", ")") { flat(it) }

fun tree(n: Node, head: Stem?) {
    if (n.kids.isEmpty()) {
        print(n.value)
        return
    }
    val col = Stem(" ")
    var head2 = head
    var tail = head
    while (tail?.next != null) tail = tail.next
    if (tail == null) head2 = col else tail.next = col
    print("(")
    for ((i, k) in n.kids.withIndex()) {
        if (i > 0) {
            print(",\n")
            var s = head2
            while (s != null) {
                print(s.str)
                s = s.next
            }
        }
        tree(k, head2)
    }
    print(")")
    tail?.next = null
}

fun main() {
    val trees = listOf(
        t(l(1), l(2), l(3), l(4), l(5), l(6), l(7), l(8)),
        t(l(1), t(t(l(2), l(3)), t(l(4), t(l(5), t(t(l(6), l(7)), l(8)))))),
        t(t(t(t(l(1), l(2)), l(3)), l(4)), l(5), l(6), l(7), l(8))
    )
    for (tr in trees) {
        println("\nTree ${flat(tr)} can be pprint'd as:")
        tree(tr, null)
        println()
    }
}
