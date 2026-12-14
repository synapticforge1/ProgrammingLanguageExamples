// Rosetta Code: Huffman coding - https://rosettacode.org/wiki/Huffman_coding
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Queue ties break on the lowest symbol (as in the Python version), so every language prints the same table.
import java.util.*

abstract class HuffmanTree(var freq: Int, var key: Char) : Comparable<HuffmanTree> {
    // compares on the frequency, then on the first symbol
    override fun compareTo(other: HuffmanTree) = if (freq != other.freq) freq - other.freq else key.compareTo(other.key)
}

class HuffmanLeaf(freq: Int, var value: Char) : HuffmanTree(freq, value)

class HuffmanNode(var left: HuffmanTree, var right: HuffmanTree) : HuffmanTree(left.freq + right.freq, left.key)

fun buildTree(charFreqs: IntArray) : HuffmanTree {

    val trees = PriorityQueue<HuffmanTree>()

    charFreqs.forEachIndexed { index, freq ->
        if(freq > 0) trees.offer(HuffmanLeaf(freq, index.toChar()))
    }

    assert(trees.size > 0)
    while (trees.size > 1) {
        val a = trees.poll()
        val b = trees.poll()
        trees.offer(HuffmanNode(a, b))
    }

    return trees.poll()
}

fun collectCodes(tree: HuffmanTree, prefix: StringBuffer, table: MutableList<Triple<Char, Int, String>>) {
    when(tree) {
        is HuffmanLeaf -> table.add(Triple(tree.value, tree.freq, prefix.toString()))
        is HuffmanNode -> {
            //traverse left
            prefix.append('0')
            collectCodes(tree.left, prefix, table)
            prefix.deleteCharAt(prefix.lastIndex)

            //traverse right
            prefix.append('1')
            collectCodes(tree.right, prefix, table)
            prefix.deleteCharAt(prefix.lastIndex)
        }
    }
}

fun main(args: Array<String>) {
    val test = "this is an example for huffman encoding"

    val maxIndex = test.max().code + 1
    val freqs = IntArray(maxIndex) //256 enough for latin ASCII table, but dynamic size is more fun

    test.forEach { freqs[it.code] += 1 }

    val tree = buildTree(freqs)

    // collect the codes, shortest first, then by symbol
    val table = mutableListOf<Triple<Char, Int, String>>()
    collectCodes(tree, StringBuffer(), table)
    table.sortWith(compareBy({ it.third.length }, { it.first }))

    println("Symbol\tWeight\tHuffman Code")
    for ((sym, freq, code) in table) println("$sym\t\t$freq\t\t$code")
}
