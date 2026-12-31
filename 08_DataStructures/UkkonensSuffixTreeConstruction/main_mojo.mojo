# Rosetta Code: Ukkonen’s suffix tree construction - https://rosettacode.org/wiki/Ukkonen%E2%80%99s_suffix_tree_construction
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Nodes are parallel lists linked by index (-1 = none); children sit in one flat table indexed node * alphabet + rank.
from std.sys import stderr
from std.time import perf_counter_ns


struct SuffixTree(Copyable, Movable):
    var text: List[Int]  # character ranks
    var alpha: Int
    var size: Int
    var start: List[Int]
    var end: List[Int]  # -2 marks a leaf (its end is leaf_end)
    var link: List[Int]
    var sidx: List[Int]
    var child: List[Int]
    var leaf_end: Int
    var active_node: Int
    var active_edge: Int
    var active_length: Int
    var remaining: Int

    def __init__(out self, text: List[Int], alpha: Int):
        self.text = text.copy()
        self.alpha = alpha
        self.size = len(text)
        self.start = List[Int]()
        self.end = List[Int]()
        self.link = List[Int]()
        self.sidx = List[Int]()
        self.child = List[Int]()
        self.leaf_end = -1
        self.active_node = 0
        self.active_edge = -1
        self.active_length = 0
        self.remaining = 0
        _ = self.new_node(-1, -1)
        for i in range(self.size):
            self.extend(i)
        self.set_suffix_index(0, 0)

    def new_node(mut self, s: Int, e: Int) -> Int:
        var idx = len(self.start)
        self.start.append(s)
        self.end.append(e)
        self.link.append(0)
        self.sidx.append(-1)
        for _ in range(self.alpha):
            self.child.append(-1)
        return idx

    def edge_length(self, n: Int) -> Int:
        if n == 0:
            return 0
        var e = self.leaf_end if self.end[n] == -2 else self.end[n]
        return e - self.start[n] + 1

    def walk_down(mut self, curr: Int) -> Bool:
        var length = self.edge_length(curr)
        if self.active_length >= length:
            self.active_edge += length
            self.active_length -= length
            self.active_node = curr
            return True
        return False

    def extend(mut self, pos: Int):
        self.leaf_end = pos
        self.remaining += 1
        var last_new = -1
        while self.remaining > 0:
            if self.active_length == 0:
                self.active_edge = pos
            var edge_char = self.text[self.active_edge]
            var nxt = self.child[self.active_node * self.alpha + edge_char]
            if nxt == -1:
                var leaf = self.new_node(pos, -2)
                self.child[self.active_node * self.alpha + edge_char] = leaf
                if last_new != -1:
                    self.link[last_new] = self.active_node
                    last_new = -1
            else:
                if self.walk_down(nxt):
                    continue
                if self.text[self.start[nxt] + self.active_length] == self.text[pos]:
                    if last_new != -1 and self.active_node != 0:
                        self.link[last_new] = self.active_node
                        last_new = -1
                    self.active_length += 1
                    break
                var split = self.new_node(self.start[nxt], self.start[nxt] + self.active_length - 1)
                self.child[self.active_node * self.alpha + edge_char] = split
                var leaf = self.new_node(pos, -2)
                self.child[split * self.alpha + self.text[pos]] = leaf
                self.start[nxt] += self.active_length
                self.child[split * self.alpha + self.text[self.start[nxt]]] = nxt
                if last_new != -1:
                    self.link[last_new] = split
                last_new = split
            self.remaining -= 1
            if self.active_node == 0 and self.active_length > 0:
                self.active_length -= 1
                self.active_edge = pos - self.remaining + 1
            elif self.active_node != 0:
                self.active_node = self.link[self.active_node]

    def set_suffix_index(mut self, n: Int, label_height: Int):
        var leaf = True
        for c in range(self.alpha):
            var ch = self.child[n * self.alpha + c]
            if ch != -1:
                leaf = False
                self.set_suffix_index(ch, label_height + self.edge_length(ch))
        if leaf:
            self.sidx[n] = self.size - label_height

    def traverse(self, n: Int, label_height: Int, mut best_h: Int, mut best_i: Int):
        if self.sidx[n] == -1:
            for c in range(self.alpha):
                var ch = self.child[n * self.alpha + c]
                if ch != -1:
                    self.traverse(ch, label_height + self.edge_length(ch), best_h, best_i)
        elif best_h < label_height - self.edge_length(n):
            best_h = label_height - self.edge_length(n)
            best_i = self.sidx[n]

    def longest_repeated(self, s: String) -> String:
        var bh = 0
        var bi = 0
        self.traverse(0, 0, bh, bi)
        if bh == 0:
            return "No repeated substring"
        return String(s[byte=bi : bi + bh])


def build(s: String) -> SuffixTree:
    # rank characters by byte value so child order is character order
    var seen = List[Bool]()
    for _ in range(256):
        seen.append(False)
    for b in s.as_bytes():
        seen[Int(b)] = True
    var rank = List[Int]()
    var alpha = 0
    for i in range(256):
        rank.append(alpha)
        if seen[i]:
            alpha += 1
    var codes = List[Int]()
    for b in s.as_bytes():
        codes.append(rank[Int(b)])
    return SuffixTree(codes, alpha)


def main() raises:
    var tests: List[String] = [
        "GEEKSFORGEEKS$",
        "AAAAAAAAAA$",
        "ABCDEFG$",
        "ABABABA$",
        "ATCGATCGA$",
        "banana$",
        "abcpqrabpqpq$",
        "pqrpqpqabab$",
    ]
    print("Longest Repeated Substring in:\n")
    for t in tests:
        var tree = build(t)
        print("  " + t + " is: " + tree.longest_repeated(t))
    print()

    var pi_digits = String(open("rsc/piDigits.txt", "r").read().strip())
    var counts: List[Int] = [1000, 10000, 100000]
    for number in counts:
        var t0 = perf_counter_ns()
        var s = String(pi_digits[byte=0:number]) + "$"
        var tree = build(s)
        var result = tree.longest_repeated(s)
        var elapsed = Int((perf_counter_ns() - t0) // 1000000)
        print("  first " + String(number) + " d.p. of Pi is: " + result)
        print("  (this took " + String(elapsed) + "ms)", file=stderr)
    print("\nTimings are written to stderr.")
