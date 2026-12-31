// Rosetta Code: Ukkonen’s suffix tree construction - https://rosettacode.org/wiki/Ukkonen%E2%80%99s_suffix_tree_construction
// Transliterated from main_go.go (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import java.io.File

const val LEAF = -2 // an end of LEAF means "the current leafEnd"

var maxChar = 128
var text = ""
var size = 0

// node arrays; node 0 is the root, so a child slot of 0 means "no child"
var startA = IntArray(0)
var endA = IntArray(0)
var linkA = IntArray(0)
var sidxA = IntArray(0)
var child = IntArray(0)
var nodeCount = 0

var root = 0
var lastNewNode = -1
var activeNode = 0
var activeEdge = -1
var activeLength = 0
var remainingSuffixCount = 0
var leafEnd = -1

fun newNode(start: Int, end: Int): Int {
    val n = nodeCount++
    startA[n] = start
    endA[n] = end
    linkA[n] = root
    sidxA[n] = -1
    return n
}

fun edgeLength(n: Int): Int {
    if (n == root) return 0
    return (if (endA[n] == LEAF) leafEnd else endA[n]) - startA[n] + 1
}

fun walkDown(curr: Int): Boolean {
    val len = edgeLength(curr)
    if (activeLength >= len) {
        activeEdge += len
        activeLength -= len
        activeNode = curr
        return true
    }
    return false
}

fun extendSuffixTree(pos: Int) {
    val c = text[pos].code
    leafEnd = pos
    remainingSuffixCount++
    lastNewNode = -1
    while (remainingSuffixCount > 0) {
        if (activeLength == 0) activeEdge = pos
        val idx = activeNode * maxChar + text[activeEdge].code
        if (child[idx] == 0) {
            child[idx] = newNode(pos, LEAF)
            if (lastNewNode != -1) {
                linkA[lastNewNode] = activeNode
                lastNewNode = -1
            }
        } else {
            val next = child[idx]
            if (walkDown(next)) continue
            if (text[startA[next] + activeLength].code == c) {
                if (lastNewNode != -1 && activeNode != root) {
                    linkA[lastNewNode] = activeNode
                    lastNewNode = -1
                }
                activeLength++
                break
            }
            val split = newNode(startA[next], startA[next] + activeLength - 1)
            child[activeNode * maxChar + text[activeEdge].code] = split
            child[split * maxChar + c] = newNode(pos, LEAF)
            startA[next] += activeLength
            child[split * maxChar + text[startA[next]].code] = next
            if (lastNewNode != -1) linkA[lastNewNode] = split
            lastNewNode = split
        }
        remainingSuffixCount--
        if (activeNode == root && activeLength > 0) {
            activeLength--
            activeEdge = pos - remainingSuffixCount + 1
        } else if (activeNode != root) {
            activeNode = linkA[activeNode]
        }
    }
}

fun setSuffixIndexByDFS(n: Int, labelHeight: Int) {
    var leaf = true
    for (i in 0 until maxChar) {
        val c = child[n * maxChar + i]
        if (c != 0) {
            leaf = false
            setSuffixIndexByDFS(c, labelHeight + edgeLength(c))
        }
    }
    if (leaf) sidxA[n] = size - labelHeight
}

fun buildSuffixTree(s: String, alphabet: Int) {
    text = s
    maxChar = alphabet
    size = s.length
    val maxNodes = 2 * size + 2
    startA = IntArray(maxNodes)
    endA = IntArray(maxNodes)
    linkA = IntArray(maxNodes)
    sidxA = IntArray(maxNodes)
    child = IntArray(maxNodes * maxChar)
    nodeCount = 0
    root = 0
    root = newNode(-1, -1)
    activeNode = root
    activeEdge = -1
    activeLength = 0
    remainingSuffixCount = 0
    leafEnd = -1
    for (i in 0 until size) extendSuffixTree(i)
    setSuffixIndexByDFS(root, 0)
}

var maxHeight = 0
var substringStartIndex = 0

fun doTraversal(n: Int, labelHeight: Int) {
    if (sidxA[n] == -1) {
        for (i in 0 until maxChar) {
            val c = child[n * maxChar + i]
            if (c != 0) doTraversal(c, labelHeight + edgeLength(c))
        }
    } else if (sidxA[n] > -1 && maxHeight < labelHeight - edgeLength(n)) {
        maxHeight = labelHeight - edgeLength(n)
        substringStartIndex = sidxA[n]
    }
}

fun getLongestRepeatedSubstring(label: String) {
    maxHeight = 0
    substringStartIndex = 0
    doTraversal(root, 0)
    val b = StringBuilder("  ${if (label.isEmpty()) text else label} is: ")
    if (maxHeight == 0) {
        b.append("No repeated substring")
    } else {
        b.append(text, substringStartIndex, substringStartIndex + maxHeight)
    }
    println(b)
}

fun main() {
    val tests = listOf(
        "GEEKSFORGEEKS$", "AAAAAAAAAA$", "ABCDEFG$", "ABABABA$",
        "ATCGATCGA$", "banana$", "abcpqrabpqpq$", "pqrpqpqabab$",
    )
    println("Longest Repeated Substring in:\n")
    for (t in tests) {
        buildSuffixTree(t, 128)
        getLongestRepeatedSubstring("")
    }
    println()

    val piStr = File("rsc/piDigits.txt").readText().trim()
    for (number in listOf(1000, 10000, 100000)) {
        val start = System.nanoTime()
        buildSuffixTree(piStr.substring(0, number) + "$", 58)
        getLongestRepeatedSubstring("first $number d.p. of Pi")
        System.err.println("  (this took ${(System.nanoTime() - start) / 1_000_000}ms)")
    }
    println("\nTimings are written to stderr.")
}
