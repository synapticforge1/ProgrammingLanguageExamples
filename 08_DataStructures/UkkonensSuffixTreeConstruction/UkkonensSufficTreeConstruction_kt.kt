import java.math.BigDecimal
import java.math.MathContext
import java.math.RoundingMode
import java.util.*

val maxChar = 128
class Node(var children: Array<Node?>, var suffixLink: Node?, var start: Int, var end: Int?, var suffixIndex: Int)
var text: String = ""
var root: Node? = null
var lastNewNode: Node? = null
var activeNode: Node? = null
var activeEdge = -1
var activeLength = 0
var remainingSuffixCount = 0
var leafEnd = -1
var rootEnd: Int? = null
var splitEnd: Int? = null
var size = -1

fun newNode(start: Int, end: Int?): Node {
    val node = Node(arrayOfNulls<Node>(maxChar), root, start, end, -1)
    return node
}

fun edgeLength(n: Node?): Int {
    if (n == root) {
        return 0
    }
    return n!!.end!! - n.start + 1
}

fun walkDown(currNode: Node?): Boolean {
    if (activeLength >= edgeLength(currNode)) {
        activeEdge += edgeLength(currNode)
        activeLength -= edgeLength(currNode)
        activeNode = currNode
        return true
    }
    return false
}

fun extendSuffixTree(pos: Int) {
    leafEnd = pos
    remainingSuffixCount++
    lastNewNode = null
    while (remainingSuffixCount > 0) {
        if (activeLength == 0) {
            activeEdge = pos
        }
        if (activeNode!!.children[text[activeEdge].toInt()] == null) {
            activeNode!!.children[text[activeEdge].toInt()] = newNode(pos, leafEnd)
            if (lastNewNode != null) {
                lastNewNode!!.suffixLink = activeNode
                lastNewNode = null
            }
        } else {
            val next = activeNode!!.children[text[activeEdge].toInt()]
            if (walkDown(next)) {
                continue
            }
            if (text[next!!.start + activeLength] == text[pos]) {
                if (lastNewNode != null && activeNode != root) {
                    lastNewNode!!.suffixLink = activeNode
                    lastNewNode = null
                }
                activeLength++
                break
            }
            val temp = next.start + activeLength - 1
            splitEnd = temp
            val split = newNode(next.start, splitEnd)
            activeNode!!.children[text[activeEdge].toInt()] = split
            split.children[text[pos].toInt()] = newNode(pos, leafEnd)
            next.start += activeLength
            split.children[text[next.start].toInt()] = next
            if (lastNewNode != null) {
                lastNewNode!!.suffixLink = split
            }
            lastNewNode = split
        }
        remainingSuffixCount--
        if (activeNode == root && activeLength > 0) {
            activeLength--
            activeEdge = pos - remainingSuffixCount + 1
        } else if (activeNode != root) {
            activeNode = activeNode!!.suffixLink
        }
    }
}

fun setSuffixIndexByDFS(n: Node?, labelHeight: Int) {
    if (n == null) {
        return
    }
    if (n.start != -1) {
    }
    var leaf = 1
    for (i in 0 until maxChar) {
        if (n.children[i] != null) {
            leaf = 0
            setSuffixIndexByDFS(n.children[i], labelHeight + edgeLength(n.children[i]))
        }
    }
    if (leaf == 1) {
        n.suffixIndex = size - labelHeight
    }
}

fun buildSuffixTree() {
    size = text.length
    val temp = -1
    rootEnd = temp
    root = newNode(-1, rootEnd)
    activeNode = root
    for (i in 0 until size) {
        extendSuffixTree(i)
    }
    val labelHeight = 0
    setSuffixIndexByDFS(root, labelHeight)
}

fun doTraversal(n: Node?, labelHeight: Int, maxHeight: IntArray, substringStartIndex: IntArray) {
    if (n == null) {
        return
    }
    if (n.suffixIndex == -1) {
        for (i in 0 until maxChar) {
            if (n.children[i] != null) {
                doTraversal(n.children[i], labelHeight + edgeLength(n.children[i]), maxHeight, substringStartIndex)
            }
        }
    } else if (n.suffixIndex > -1 && maxHeight[0] < labelHeight - edgeLength(n)) {
        maxHeight[0] = labelHeight - edgeLength(n)
        substringStartIndex[0] = n.suffixIndex
    }
}

fun getLongestRepeatedSubstring(s: String) {
    val maxHeight = intArrayOf(0)
    val substringStartIndex = intArrayOf(0)
    doTraversal(root, 0, maxHeight, substringStartIndex)
    if (s == "") {
        print("  $text is: ")
    } else {
        print("  $s is: ")
    }
    var k = 0
    while (k < maxHeight[0]) {
        print(text[k + substringStartIndex[0]])
        k++
    }
    if (k == 0) {
        print("No repeated substring")
    }
    println()
}

fun calculatePi(): BigDecimal {
    val one = BigDecimal.ONE
    val two = BigDecimal(2)
    val four = BigDecimal(4)
    val prec = MathContext(325 * 1024, RoundingMode.HALF_UP)
    var a = BigDecimal(1).setScale(prec.precision())
    val g = BigDecimal(0).setScale(prec.precision())
    val t = BigDecimal(0).setScale(prec.precision())
    val u = BigDecimal(0).setScale(prec.precision())
    g.divide(a, prec)
    val sum = BigDecimal(0)
    var pow = BigDecimal(2)
    while (a.compareTo(g) != 0) {
        t.add(a, g)
        t.divide(t, two)
        g.sqrt(u.multiply(a, prec))
        a.set(t)
        pow.multiply(pow, two)
        t.subtract(t.multiply(a, a), u.multiply(g, g))
        sum.add(sum, t.multiply(t, pow))
    }
    t.multiply(a, a)
    t.multiply(t, four)
    val pi = t.divide(t, u.subtract(one, sum), prec)
    return pi
}

fun main() {
    val tests = arrayOf(
        "GEEKSFORGEEKS$",
        "AAAAAAAAAA$",
        "ABCDEFG$",
        "ABABABA$",
        "ATCGATCGA$",
        "banana$",
        "abcpqrabpqpq$",
        "pqrpqpqabab$"
    )
    println("Longest Repeated Substring in:\n")
    for (test in tests) {
        text = test
        buildSuffixTree()
        getLongestRepeatedSubstring("")
    }
    println()
    val pi = calculatePi()
    var piStr = pi.toString()
    var piStr = piStr.substring(2)
    val numbers = intArrayOf(1e3.toInt(), 1e4.toInt(), 1e5.toInt())
    var maxChar = 58
    for (number in numbers) {
        val start = System.currentTimeMillis()
        var text = piStr.substring(0, number) + "$"
        buildSuffixTree()
        getLongestRepeatedSubstring("first $number d.p. of Pi")
        val elapsed = System.currentTimeMillis() - start
        println("  (this took $elapsed ms)\n")
    }
}


