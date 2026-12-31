// Rosetta Code: Ukkonen’s suffix tree construction - https://rosettacode.org/wiki/Ukkonen%E2%80%99s_suffix_tree_construction
// Transliterated from main_go.go (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

let leaf = -2 // an end of leaf means "the current leafEnd"

var maxChar = 128
var text: [UInt8] = []
var size = 0

// node arrays; node 0 is the root, so a child slot of 0 means "no child"
var startA: [Int] = []
var endA: [Int] = []
var linkA: [Int] = []
var sidxA: [Int] = []
var child: [Int32] = []
var nodeCount = 0

var root = 0
var lastNewNode = -1
var activeNode = 0
var activeEdge = -1
var activeLength = 0
var remainingSuffixCount = 0
var leafEnd = -1

func newNode(_ start: Int, _ end: Int) -> Int {
    let n = nodeCount
    nodeCount += 1
    startA[n] = start
    endA[n] = end
    linkA[n] = root
    sidxA[n] = -1
    return n
}

func edgeLength(_ n: Int) -> Int {
    if n == root { return 0 }
    return (endA[n] == leaf ? leafEnd : endA[n]) - startA[n] + 1
}

func walkDown(_ curr: Int) -> Bool {
    let len = edgeLength(curr)
    if activeLength >= len {
        activeEdge += len
        activeLength -= len
        activeNode = curr
        return true
    }
    return false
}

func extendSuffixTree(_ pos: Int) {
    let c = Int(text[pos])
    leafEnd = pos
    remainingSuffixCount += 1
    lastNewNode = -1
    while remainingSuffixCount > 0 {
        if activeLength == 0 { activeEdge = pos }
        let idx = activeNode * maxChar + Int(text[activeEdge])
        if child[idx] == 0 {
            child[idx] = Int32(newNode(pos, leaf))
            if lastNewNode != -1 {
                linkA[lastNewNode] = activeNode
                lastNewNode = -1
            }
        } else {
            let next = Int(child[idx])
            if walkDown(next) { continue }
            if Int(text[startA[next] + activeLength]) == c {
                if lastNewNode != -1 && activeNode != root {
                    linkA[lastNewNode] = activeNode
                    lastNewNode = -1
                }
                activeLength += 1
                break
            }
            let split = newNode(startA[next], startA[next] + activeLength - 1)
            child[activeNode * maxChar + Int(text[activeEdge])] = Int32(split)
            child[split * maxChar + c] = Int32(newNode(pos, leaf))
            startA[next] += activeLength
            child[split * maxChar + Int(text[startA[next]])] = Int32(next)
            if lastNewNode != -1 { linkA[lastNewNode] = split }
            lastNewNode = split
        }
        remainingSuffixCount -= 1
        if activeNode == root && activeLength > 0 {
            activeLength -= 1
            activeEdge = pos - remainingSuffixCount + 1
        } else if activeNode != root {
            activeNode = linkA[activeNode]
        }
    }
}

func setSuffixIndexByDFS(_ n: Int, _ labelHeight: Int) {
    var isLeaf = true
    for i in 0..<maxChar {
        let c = Int(child[n * maxChar + i])
        if c != 0 {
            isLeaf = false
            setSuffixIndexByDFS(c, labelHeight + edgeLength(c))
        }
    }
    if isLeaf { sidxA[n] = size - labelHeight }
}

func buildSuffixTree(_ s: String, _ alphabet: Int) {
    text = Array(s.utf8)
    maxChar = alphabet
    size = text.count
    let maxNodes = 2 * size + 2
    startA = [Int](repeating: 0, count: maxNodes)
    endA = [Int](repeating: 0, count: maxNodes)
    linkA = [Int](repeating: 0, count: maxNodes)
    sidxA = [Int](repeating: 0, count: maxNodes)
    child = [Int32](repeating: 0, count: maxNodes * maxChar)
    nodeCount = 0
    root = 0
    root = newNode(-1, -1)
    activeNode = root
    activeEdge = -1
    activeLength = 0
    remainingSuffixCount = 0
    leafEnd = -1
    for i in 0..<size { extendSuffixTree(i) }
    setSuffixIndexByDFS(root, 0)
}

var maxHeight = 0
var substringStartIndex = 0

func doTraversal(_ n: Int, _ labelHeight: Int) {
    if sidxA[n] == -1 {
        for i in 0..<maxChar {
            let c = Int(child[n * maxChar + i])
            if c != 0 { doTraversal(c, labelHeight + edgeLength(c)) }
        }
    } else if sidxA[n] > -1 && maxHeight < labelHeight - edgeLength(n) {
        maxHeight = labelHeight - edgeLength(n)
        substringStartIndex = sidxA[n]
    }
}

func getLongestRepeatedSubstring(_ label: String) {
    maxHeight = 0
    substringStartIndex = 0
    doTraversal(root, 0)
    var line = "  \(label.isEmpty ? String(decoding: text, as: UTF8.self) : label) is: "
    if maxHeight == 0 {
        line += "No repeated substring"
    } else {
        line += String(decoding: text[substringStartIndex..<(substringStartIndex + maxHeight)], as: UTF8.self)
    }
    print(line)
}

let tests = [
    "GEEKSFORGEEKS$", "AAAAAAAAAA$", "ABCDEFG$", "ABABABA$",
    "ATCGATCGA$", "banana$", "abcpqrabpqpq$", "pqrpqpqabab$",
]
print("Longest Repeated Substring in:\n")
for t in tests {
    buildSuffixTree(t, 128)
    getLongestRepeatedSubstring("")
}
print("")

let piStr = try! String(contentsOfFile: "rsc/piDigits.txt", encoding: .utf8).trimmingCharacters(in: .whitespacesAndNewlines)
for number in [1000, 10000, 100000] {
    let start = Date()
    buildSuffixTree(String(piStr.prefix(number)) + "$", 58)
    getLongestRepeatedSubstring("first \(number) d.p. of Pi")
    let ms = Int(Date().timeIntervalSince(start) * 1000)
    FileHandle.standardError.write("  (this took \(ms)ms)\n".data(using: .utf8)!)
}
print("\nTimings are written to stderr.")
