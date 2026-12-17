# Rosetta Code: Word ladder - https://rosettacode.org/wiki/Word_ladder
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script

struct Ladder:
    var words: List[String]
    var adj: List[List[Int]]

    def __init__(out self):
        self.words = []
        self.adj = []

def build_map(raw: List[String]) raises -> Ladder:
    var d = Ladder()
    for k in range(len(raw)):
        var w = String(raw[k].strip()).lower()
        if w.byte_length() > 0:
            d.words.append(w)
    var buckets = Dict[String, List[Int]]()
    var order: List[String] = []
    for i in range(len(d.words)):
        var word = d.words[i]
        var n = word.byte_length()
        for j in range(n):
            var head = String(word[byte=0:j])
            var tail = String(word[byte=j + 1 : n])
            var pattern = head + "_" + tail
            if pattern not in buckets:
                buckets[pattern] = []
                order.append(pattern)
            buckets[pattern].append(i)
        d.adj.append([])
    for p in range(len(order)):
        var neighbors = buckets[order[p]].copy()
        for a in range(len(neighbors)):
            for b in range(len(neighbors)):
                if neighbors[a] != neighbors[b]:
                    d.adj[neighbors[a]].append(neighbors[b])
    return d^

def find_path(m: Ladder, w1: String, w2: String) -> String:
    var start = -1
    var end = -1
    for i in range(len(m.words)):
        if m.words[i] == w1 and start < 0:
            start = i
        if m.words[i] == w2 and end < 0:
            end = i
    if start < 0:
        return "Word '" + w1 + "' not in dictionary."
    if end < 0:
        return "Word '" + w2 + "' not in dictionary."
    var prev = List[Int](length=len(m.words), fill=-2)
    prev[start] = -1
    var front: List[Int] = [start]
    var head = 0
    while head < len(front):
        var curr = front[head]
        head += 1
        for q in range(len(m.adj[curr])):
            var n = m.adj[curr][q]
            if prev[n] == -2:
                prev[n] = curr
                if n == end:
                    var res: List[String] = []
                    var c = n
                    while c != -1:
                        res.append(m.words[c])
                        c = prev[c]
                    var out = String("")
                    for r in range(len(res) - 1, -1, -1):
                        if out.byte_length() > 0:
                            out += " -> "
                        out += res[r]
                    return out
                front.append(n)
    return w1 + " can not be turned into " + w2

def main() raises:
    var text: String
    with open("rsc/unixdict.txt", "r") as f:
        text = f.read()
    var raw: List[String] = []
    for line in text.split("\n"):
        raw.append(String(line))
    var m = build_map(raw)
    var tests: List[String] = ["boy man", "girl lady", "john jane", "alien drool", "child adult"]
    for t in tests:
        var parts = t.split(" ")
        print(find_path(m, String(parts[0]), String(parts[1])))
