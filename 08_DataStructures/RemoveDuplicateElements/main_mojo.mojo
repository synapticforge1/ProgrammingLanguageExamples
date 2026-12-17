# Rosetta Code: Remove duplicate elements - https://rosettacode.org/wiki/Remove_duplicate_elements
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo lists hold one type, so each item is a (is_number, text) pair instead of Python's mixed list.


@fieldwise_init
struct Item(Copyable):
    var is_num: Bool
    var text: String

    def shown(self) -> String:
        if self.is_num:
            return self.text
        return "'" + self.text + "'"

    def same(self, other: Item) -> Bool:
        return self.is_num == other.is_num and self.text == other.text


def main():
    var items: List[Item] = [
        Item(True, "1"), Item(True, "2"), Item(True, "3"),
        Item(False, "a"), Item(False, "b"), Item(False, "c"),
        Item(True, "2"), Item(True, "3"), Item(True, "4"),
        Item(False, "b"), Item(False, "c"), Item(False, "d"),
    ]
    var unique: List[Item] = []
    for x in items:
        var found = False
        for u in unique:
            if u.same(x):
                found = True
                break
        if not found:
            unique.append(x.copy())
    var out = String("[")
    for i in range(len(unique)):
        if i > 0:
            out += ", "
        out += unique[i].shown()
    out += "]"
    print(out)
