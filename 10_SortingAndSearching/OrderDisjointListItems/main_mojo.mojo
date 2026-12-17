# Rosetta Code: Order disjoint list items - https://rosettacode.org/wiki/Order_disjoint_list_items
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: Mojo has no %-24r format spec, so the padding of the quoted text is done by hand.


def count_of(xs: List[String], item: String) -> Int:
    var n = 0
    for x in xs:
        if x == item:
            n += 1
    return n


def index_from(xs: List[String], item: String, start: Int) raises -> Int:
    for i in range(start, len(xs)):
        if xs[i] == item:
            return i
    raise Error("item not found")


# Modifies data in place.
def order_disjoint_list_items(mut data: List[String], items: List[String]) raises:
    var itemindices: List[Int] = []
    for k in range(len(items)):
        var item = items[k]
        # visit each distinct item once, at its first appearance (a set in the Python)
        var seen = False
        for j in range(k):
            if items[j] == item:
                seen = True
        if seen:
            continue
        var itemcount = count_of(items, item)
        var last = -1
        for _ in range(itemcount):
            last = index_from(data, item, last + 1)
            itemindices.append(last)
    sort(itemindices)
    for k in range(len(itemindices)):
        data[itemindices[k]] = items[k]


def pad(s: String, width: Int) -> String:
    var r = repr(s)
    var n = len(r.codepoints())
    return r + String(" ") * (width - n) if n < width else r


def split_words(s: String) -> List[String]:
    var out: List[String] = []
    for w in s.split():
        out.append(String(w))
    return out^


def chars(s: String) -> List[String]:
    var out: List[String] = []
    for c in s.codepoints():
        out.append(String(c))
    return out^


def main() raises:
    var cases: List[Tuple[List[String], List[String]]] = [
        (split_words("the cat sat on the mat"), split_words("mat cat")),
        (split_words("the cat sat on the mat"), split_words("cat mat")),
        (chars("ABCABCABC"), chars("CACA")),
        (chars("ABCABDABE"), chars("EADA")),
        (chars("AB"), chars("B")),
        (chars("AB"), chars("BA")),
        (chars("ABBA"), chars("BA")),
        (chars(""), chars("")),
        (chars("A"), chars("A")),
        (chars("AB"), chars("")),
        (chars("ABBA"), chars("AB")),
        (chars("ABAB"), chars("AB")),
        (chars("ABAB"), chars("BABA")),
        (chars("ABCCBA"), chars("ACAC")),
        (chars("ABCCBA"), chars("CACA")),
    ]
    for c in cases:
        var data = c[0].copy()
        var items = c[1].copy()
        var line = "Data M: " + pad(" ".join(data), 24) + " Order N: " + pad(" ".join(items), 9) + " "
        order_disjoint_list_items(data, items)
        print(line + "-> M' " + repr(" ".join(data)))
