# Rosetta Code: Natural sorting - https://rosettacode.org/wiki/Natural_sorting
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no regex library, so the three regex selectors are hand-written scans over the code points.


comptime uc_normal = "ACEINOUY"
comptime lc_normal = "aceinouy"


struct Item(Copyable, Movable):
    var key: String
    var value: String
    var idx: Int

    def __init__(out self, key: String, value: String, idx: Int):
        self.key = key
        self.value = value
        self.idx = idx


def item_before(a: Item, b: Item) -> Bool:
    # Code point order (UTF-8 byte order is the same); ties keep input order like Python's stable sort.
    if a.key == b.key:
        return a.idx < b.idx
    return a.key < b.key


def to_display_string(s: String) -> String:
    var r = s.replace("\t", "\\t")
    r = r.replace("\n", "\\n")
    r = r.replace("\u000b", "\\u000b")
    r = r.replace("\u000c", "\\u000c")
    r = r.replace("\r", "\\r")
    return r


def selector1(s: String) -> String:
    var i = 0
    var n = s.byte_length()
    while i < n and s[byte=i : i + 1] == " ":
        i += 1
    return String(s[byte=i:n])


def selector2(s: String) -> String:
    var r = String()
    var run = 0
    for c in s.codepoints():
        if String(c) == " ":
            run += 1
        else:
            if run == 1:
                r += " "
            elif run >= 2:
                r += " "
            run = 0
            r += String(c)
    if run >= 1:
        r += " "
    return r


def is_space(c: String) -> Bool:
    return (
        c == " "
        or c == "\t"
        or c == "\n"
        or c == "\u000b"
        or c == "\u000c"
        or c == "\r"
    )


def selector3(s: String) -> String:
    var r = String()
    for c in s.codepoints():
        var cs = String(c)
        if is_space(cs):
            r += " "
        else:
            r += cs
    return r


def selector4(s: String) -> String:
    return s.lower()


def selector5(s: String) -> String:
    var r = String()
    var digits = String()
    for c in s.codepoints():
        var cs = String(c)
        if cs >= "0" and cs <= "9":
            digits += cs
        else:
            if digits.byte_length() > 0:
                r += "0" * (20 - digits.byte_length()) + digits
                digits = String()
            r += cs
    if digits.byte_length() > 0:
        r += "0" * (20 - digits.byte_length()) + digits
    return r


def selector6(s: String) -> String:
    var low = s.lower()
    if low.startswith("the "):
        return String(s[byte=4 : s.byte_length()])
    if low.startswith("an "):
        return String(s[byte=3 : s.byte_length()])
    if low.startswith("a "):
        return String(s[byte=2 : s.byte_length()])
    return s


def index_in(group: String, c: String) -> Bool:
    for g in group.codepoints():
        if String(g) == c:
            return True
    return False


def selector7(s: String) -> String:
    var uc_accented: List[String] = ["ÀÁÂÃÄÅ", "Ç", "ÈÉÊË", "ÌÍÎÏ", "Ñ", "ÒÓÔÕÖØ", "ÙÚÛÜ", "ÝŸ"]
    var lc_accented: List[String] = ["àáâãäå", "ç", "èéêë", "ìíîï", "ñ", "òóôõöø", "ùúûü", "ýÿ"]
    var r = String()
    for c in s.codepoints():
        var cs = String(c)
        var found = False
        for i in range(len(uc_accented)):
            if index_in(uc_accented[i], cs):
                r += String(uc_normal[byte=i : i + 1])
                found = True
                break
        if not found:
            for i in range(len(lc_accented)):
                if index_in(lc_accented[i], cs):
                    r += String(lc_normal[byte=i : i + 1])
                    found = True
                    break
        if not found:
            r += cs
    return r.lower()


def selector8(s: String) -> String:
    var r = s.replace("Æ", "AE").replace("Ĳ", "IJ").replace("Œ", "OE")
    return r.replace("æ", "ae").replace("ĳ", "ij").replace("œ", "oe")


def selector9(s: String) -> String:
    return s.replace("ß", "ss").replace("ſ", "s").replace("ʒ", "s")


def sort_and_print(
    values: List[String], kind: Int, display: Bool
):
    var items = List[Item]()
    for i in range(len(values)):
        var v = values[i]
        var k: String
        if kind == 1:
            k = selector1(v)
        elif kind == 2:
            k = selector2(v)
        elif kind == 3:
            k = selector3(v)
        elif kind == 4:
            k = selector4(v)
        elif kind == 5:
            k = selector5(v)
        elif kind == 6:
            k = selector6(v)
        elif kind == 7:
            k = selector7(v)
        elif kind == 8:
            k = selector8(v)
        else:
            k = selector9(v)
        items.append(Item(k, v, i))
    sort(items, cmp_fn=item_before)
    for it in items:
        if display:
            print("'" + to_display_string(it.value) + "'")
        else:
            print("'" + it.value + "'")


def main() raises:
    print("The 9 string lists, sorted 'naturally':\n")

    var s1: List[String] = [
        "ignore leading spaces: 2-2",
        " ignore leading spaces: 2-1",
        "  ignore leading spaces: 2+0",
        "   ignore leading spaces: 2+1",
    ]
    sort_and_print(s1, 1, False)

    var s2: List[String] = [
        "ignore m.a.s spaces: 2-2",
        "ignore m.a.s  spaces: 2-1",
        "ignore m.a.s   spaces: 2+0",
        "ignore m.a.s    spaces: 2+1",
    ]
    print()
    sort_and_print(s2, 2, False)

    var s3: List[String] = [
        "Equiv. spaces: 3-3",
        "Equiv.\rspaces: 3-2",
        "Equiv.\u000cspaces: 3-1",
        "Equiv.\u000bspaces: 3+0",
        "Equiv.\nspaces: 3+1",
        "Equiv.\tspaces: 3+2",
    ]
    print()
    sort_and_print(s3, 3, True)

    var s4: List[String] = [
        "cASE INDEPENENT: 3-2",
        "caSE INDEPENENT: 3-1",
        "casE INDEPENENT: 3+0",
        "case INDEPENENT: 3+1",
    ]
    print()
    sort_and_print(s4, 4, False)

    var s5: List[String] = [
        "foo100bar99baz0.txt",
        "foo100bar10baz0.txt",
        "foo1000bar99baz10.txt",
        "foo1000bar99baz9.txt",
    ]
    print()
    sort_and_print(s5, 5, False)

    var s6: List[String] = [
        "The Wind in the Willows",
        "The 40th step more",
        "The 39 steps",
        "Wanda",
    ]
    print()
    sort_and_print(s6, 6, False)

    var s7: List[String] = [
        "Equiv. ý accents: 2-2",
        "Equiv. Ý accents: 2-1",
        "Equiv. y accents: 2+0",
        "Equiv. Y accents: 2+1",
    ]
    print()
    sort_and_print(s7, 7, False)

    var s8: List[String] = ["Ĳ ligatured ij", "no ligature"]
    print()
    sort_and_print(s8, 8, False)

    var s9: List[String] = [
        "Start with an ʒ: 2-2",
        "Start with an ſ: 2-1",
        "Start with an ß: 2+0",
        "Start with an s: 2+1",
    ]
    print()
    sort_and_print(s9, 9, False)
