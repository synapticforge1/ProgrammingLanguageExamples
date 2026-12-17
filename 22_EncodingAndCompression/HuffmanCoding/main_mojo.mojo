# Rosetta Code: Huffman coding - https://rosettacode.org/wiki/Huffman_coding
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: Mojo has no heapq, so the smallest node is found by a linear scan using the same ordering Python's list
# comparison gives heap entries (weight, then the (symbol, code) pairs in order); the result is identical.


struct Node(Copyable, Movable):
    var wt: Int
    var syms: List[String]
    var codes: List[String]

    def __init__(out self, wt: Int, var syms: List[String], var codes: List[String]):
        self.wt = wt
        self.syms = syms^
        self.codes = codes^


def less(a: Node, b: Node) -> Bool:
    if a.wt != b.wt:
        return a.wt < b.wt
    var n = len(a.syms)
    if len(b.syms) < n:
        n = len(b.syms)
    for i in range(n):
        if a.syms[i] != b.syms[i]:
            return a.syms[i] < b.syms[i]
        if a.codes[i] != b.codes[i]:
            return a.codes[i] < b.codes[i]
    return len(a.syms) < len(b.syms)


def pop_min(mut heap: List[Node]) -> Node:
    var best = 0
    for i in range(1, len(heap)):
        if less(heap[i], heap[best]):
            best = i
    return heap.pop(best)


struct Entry(Copyable, Movable):
    var sym: String
    var code: String

    def __init__(out self, sym: String, code: String):
        self.sym = sym
        self.code = code


def entry_first(a: Entry, b: Entry) -> Bool:
    var la = a.code.byte_length()
    var lb = b.code.byte_length()
    if la != lb:
        return la < lb
    if a.sym != b.sym:
        return a.sym < b.sym
    return a.code < b.code


def encode(syms: List[String], freqs: List[Int]) -> List[Entry]:
    var heap = List[Node]()
    for i in range(len(syms)):
        heap.append(Node(freqs[i], [syms[i]], [String("")]))
    while len(heap) > 1:
        var lo = pop_min(heap)
        var hi = pop_min(heap)
        var s = List[String]()
        var c = List[String]()
        for i in range(len(lo.syms)):
            s.append(lo.syms[i])
            c.append("0" + lo.codes[i])
        for i in range(len(hi.syms)):
            s.append(hi.syms[i])
            c.append("1" + hi.codes[i])
        heap.append(Node(lo.wt + hi.wt, s^, c^))
    var root = pop_min(heap)
    var out = List[Entry]()
    for i in range(len(root.syms)):
        out.append(Entry(root.syms[i], root.codes[i]))
    sort(out, cmp_fn=entry_first)
    return out^


def main() raises:
    var txt = "this is an example for huffman encoding"
    var syms = List[String]()
    var freqs = List[Int]()
    for cp in txt.codepoints():
        var ch = String(cp)
        var found = False
        for i in range(len(syms)):
            if syms[i] == ch:
                freqs[i] += 1
                found = True
                break
        if not found:
            syms.append(ch)
            freqs.append(1)
    var huff = encode(syms, freqs)
    print("Symbol\tWeight\tHuffman Code")
    for e in huff:
        var w = 0
        for i in range(len(syms)):
            if syms[i] == e.sym:
                w = freqs[i]
        print(e.sym + "\t\t" + String(w) + "\t\t" + e.code)
