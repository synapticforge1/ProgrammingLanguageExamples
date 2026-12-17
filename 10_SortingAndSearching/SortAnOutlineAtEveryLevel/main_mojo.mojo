# Rosetta Code: Sort an outline at every level - https://rosettacode.org/wiki/Sort_an_outline_at_every_level
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: the outline tree is parallel lists linked by index (-1 = none); sort() takes a plain function, so each
# sibling group's texts are sorted and the children are then reordered to match.


def asc(a: String, b: String) -> Bool:
    return a < b


def desc(a: String, b: String) -> Bool:
    return a > b


struct Outline(Copyable, Movable):
    var text: List[String]
    var level: List[Int]
    var children: List[List[Int]]
    var indent: String

    def __init__(out self):
        self.text = []
        self.level = []
        self.children = []
        self.indent = "    "

    def add(mut self, text: String, level: Int) -> Int:
        self.text.append(text)
        self.level.append(level)
        self.children.append(List[Int]())
        return len(self.text) - 1

    def sort_entry(mut self, idx: Int, ascending: Bool, level: Int):
        var kids = self.children[idx].copy()
        for k in kids:
            self.sort_entry(k, ascending, level)
        if level == 0 or level == self.level[idx]:
            var texts: List[String] = []
            for k in kids:
                texts.append(self.text[k])
            if ascending:
                sort(texts, cmp_fn=asc)
            else:
                sort(texts, cmp_fn=desc)
            var used: List[Bool] = []
            for _ in kids:
                used.append(False)
            var out: List[Int] = []
            for t in texts:
                for j in range(len(kids)):
                    if not used[j] and self.text[kids[j]] == t:
                        used[j] = True
                        out.append(kids[j])
                        break
            self.children[idx] = out^

    def sort_outline(mut self, ascending: Bool) -> String:
        self.sort_entry(0, ascending, 0)
        return self.render()

    def entry_string(self, idx: Int) -> String:
        var result = self.indent * self.level[idx] + self.text[idx] + "\n"
        for c in self.children[idx]:
            result += self.entry_string(c)
        return result

    def render(self) -> String:
        return self.entry_string(0)


def split_line(line: String) -> Tuple[String, String]:
    var bytes = line.as_bytes()
    for i in range(len(bytes)):
        if bytes[i] != 32 and bytes[i] != 9:
            return (String(line[byte=0:i]), String(line[byte=i : len(bytes)]))
    return (line, String(" "))


def first_indent_func(lines: List[String]) -> String:
    for line in lines:
        var ind = split_line(line)[0]
        if ind.byte_length() > 0:
            return ind
    return "    "


def parent_index_func(levels: List[Int], parent_level: Int) -> Int:
    for i in range(len(levels) - 1, -1, -1):
        if levels[i] == parent_level:
            return i
    return -1


def initialise_outline(text: String) raises -> Outline:
    var o = Outline()
    _ = o.add("", 0)
    # position in `nodes` -> outline index (nodes[0] is the root)
    var nodes: List[Int] = [0]
    var lines: List[String] = []
    for p in text.split("\n"):
        lines.append(String(p))
    var first_indent = first_indent_func(lines)
    var parent_index = 0
    var previous_indent = 0
    if " " in first_indent and "\t" in first_indent:
        raise Error("Mixed tabs and spaces are not allowed")
    var ilen = first_indent.byte_length()
    for i in range(len(lines)):
        var parts = split_line(lines[i])
        var blank = parts[0]
        var content = parts[1]
        var current_indent = blank.byte_length() // ilen
        if current_indent * ilen != blank.byte_length():
            raise Error("Invalid indentation on line " + String(i))
        if current_indent > previous_indent:
            parent_index = i
        elif current_indent < previous_indent:
            parent_index = parent_index_func(o.level, current_indent)
        previous_indent = current_indent
        var e = o.add(content, current_indent + 1)
        o.children[nodes[parent_index]].append(e)
        nodes.append(e)
    o.indent = first_indent
    return o^


def main() raises:
    var outline_4spaces = initialise_outline(
        "\nzeta\n    beta\n    gamma\n        lambda\n        kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon"
    )
    var outline_1tab = initialise_outline(
        "\nzeta\n\tgamma\n\t\tmu\n\t\tlambda\n\t\tkappa\n\tdelta\n\tbeta\nalpha\n\ttheta\n\tiota\n\tepsilon"
    )

    print("Given the text containing spaces: " + outline_4spaces.render())
    print("The ascending sorted text is: " + outline_4spaces.sort_outline(True))
    print("The descending sorted text is: " + outline_4spaces.sort_outline(False))

    print("Given the text containing tabs: " + outline_1tab.render())
    print("The ascending sorted text is: " + outline_1tab.sort_outline(True))
    print("The descending sorted text is: " + outline_1tab.sort_outline(False))

    try:
        print("Trying to parse the first bad outline:")
        _ = initialise_outline(
            "\nalpha\n    epsilon\n\tiota\n    theta\nzeta\n    beta\n    delta\n    gamma\n    \tkappa\n        lambda\n        mu"
        )
    except e:
        print("Error: " + String(e))

    try:
        print("Trying to parse the second bad outline:")
        _ = initialise_outline(
            "\nzeta\n    beta\n   gamma\n        lambda\n         kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon"
        )
    except e:
        print("Error: " + String(e))
