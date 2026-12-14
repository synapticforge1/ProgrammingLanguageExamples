// Rosetta Code: Tree datastructures - https://rosettacode.org/wiki/Tree_datastructures
// Transliterated from main_py.py (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// nest form: a name and a (possibly empty) list of child nodes
data class Node(val name: String, val children: MutableList<Node> = mutableListOf())

// indent form: an ordered list of (depth, name)
data class Item(val depth: Int, val name: String)

fun toIndent(node: Node, depth: Int, flat: MutableList<Item>) {
    flat.add(Item(depth, node.name))
    for (child in node.children) toIndent(child, depth + 1, flat)
}

// Consumes the items at this depth from pos[0] on, adding them (and their descendants) to parent.
fun toNest(flat: List<Item>, pos: IntArray, depth: Int, parent: Node) {
    while (pos[0] < flat.size && flat[pos[0]].depth == depth) {
        val child = Node(flat[pos[0]].name)
        pos[0]++
        parent.children.add(child)
        toNest(flat, pos, depth + 1, child)
    }
}

// Python repr of a nest node: ('name', [child, ...])
fun repr(n: Node): String = "('${n.name}', ${reprList(n.children)})"
fun reprList(kids: List<Node>): String = kids.joinToString(", ", "[", "]") { repr(it) }

// pprint with width 25: break what does not fit
fun pp(n: Node, indent: Int, allow: Int): String {
    val r = repr(n)
    if (r.length <= 25 - indent - allow) return r
    return "('${n.name}',\n" + " ".repeat(indent + 1) + ppList(n.children, indent + 1, allow + 1) + ")"
}

fun ppList(kids: List<Node>, indent: Int, allow: Int): String {
    val r = reprList(kids)
    if (r.length <= 25 - indent - allow) return r
    val parts = kids.mapIndexed { i, k -> pp(k, indent + 1, if (i == kids.size - 1) allow + 1 else 1) }
    return "[" + parts.joinToString(",\n" + " ".repeat(indent + 1)) + "]"
}

fun ppIndent(flat: List<Item>): String {
    val items = flat.map { "(${it.depth}, '${it.name}')" }
    val one = "[" + items.joinToString(", ") + "]"
    return if (one.length <= 25) one else "[" + items.joinToString(",\n ") + "]"
}

fun main() {
    println("Start Nest format:")
    val nest = Node("RosettaCode", mutableListOf(
        Node("rocks", mutableListOf(Node("code"), Node("comparison"), Node("wiki"))),
        Node("mocks", mutableListOf(Node("trolling")))))
    println(pp(nest, 0, 0))

    println("\n... To Indent format:")
    val asInd = mutableListOf<Item>()
    toIndent(nest, 0, asInd)
    println(ppIndent(asInd))

    println("\n... To Nest format:")
    val root = Node(asInd[0].name)
    toNest(asInd, intArrayOf(1), 1, root)
    println(pp(root, 0, 0))

    if (nest != root) println("Whoops round-trip issues")
}
