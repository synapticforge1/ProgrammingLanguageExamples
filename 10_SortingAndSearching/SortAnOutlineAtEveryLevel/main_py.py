# Rosetta Code: Sort an outline at every level - https://rosettacode.org/wiki/Sort_an_outline_at_every_level
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
from enum import Enum
from typing import List, Tuple

class Sort(Enum):
    ASCENDING = 1
    DESCENDING = 2

class OutlineEntry:
    def __init__(self, text: str, level: int, parent: 'OutlineEntry'):
        self.text = text
        self.level = level
        self.parent = parent
        self.children: List[OutlineEntry] = []

    def __lt__(self, other: 'OutlineEntry') -> bool:
        return self.text < other.text

    def sort(self, sort_type: Sort, level: int) -> 'OutlineEntry':
        for child in self.children:
            child.sort(sort_type, level)

        if level == 0 or level == self.level:
            if sort_type == Sort.ASCENDING:
                self.children.sort()
            elif sort_type == Sort.DESCENDING:
                self.children.sort(reverse=True)

        return self

    def to_string(self, base_indent: str) -> str:
        result = base_indent * self.level + self.text + "\n"
        for child in self.children:
            result += child.to_string(base_indent)
        return result

class Outline:
    def __init__(self, root: OutlineEntry, base_indent: str):
        self.root = root
        self.base_indent = base_indent

    def sort(self, sort_type: Sort) -> 'Outline':
        self.root.sort(sort_type, 0)
        return self

    def __str__(self) -> str:
        return self.root.to_string(self.base_indent)

def initialise_outline(text: str) -> Outline:
    root = OutlineEntry("", 0, None)
    children = [root]

    lines = text.split("\n")
    first_indent = first_indent_func(lines)
    parent_index = 0
    previous_indent = 0

    if " " in first_indent and "\t" in first_indent:
        raise AssertionError("Mixed tabs and spaces are not allowed")

    for i, line in enumerate(lines):
        blank, content = split_line(line)
        current_indent = len(blank) // len(first_indent)

        if current_indent * len(first_indent) != len(blank):
            raise AssertionError(f"Invalid indentation on line {i}")

        if current_indent > previous_indent:
            parent_index = i
        elif current_indent < previous_indent:
            parent_index = parent_index_func(children, current_indent)
        previous_indent = current_indent

        entry = OutlineEntry(content, current_indent + 1, children[parent_index])
        entry.parent.children.append(entry)
        children.append(entry)

    return Outline(root, first_indent)

def parent_index_func(children: List[OutlineEntry], parent_level: int) -> int:
    for i in range(len(children) - 1, -1, -1):
        if children[i].level == parent_level:
            return i
    return -1

def first_indent_func(lines: List[str]) -> str:
    for line in lines:
        indent = split_line(line)[0]
        if indent:
            return indent
    return "    "

def split_line(line: str) -> Tuple[str, str]:
    for i, ch in enumerate(line):
        if ch not in (' ', '\t'):
            return line[:i], line[i:]
    return line, " "

def main():
    outline_4spaces = initialise_outline("""
zeta
    beta
    gamma
        lambda
        kappa
        mu
    delta
alpha
    theta
    iota
    epsilon""")

    outline_1tab = initialise_outline("""
zeta
	gamma
		mu
		lambda
		kappa
	delta
	beta
alpha
	theta
	iota
	epsilon""")

    print(f"Given the text containing spaces: {outline_4spaces}")
    print(f"The ascending sorted text is: {outline_4spaces.sort(Sort.ASCENDING)}")
    print(f"The descending sorted text is: {outline_4spaces.sort(Sort.DESCENDING)}")

    print(f"Given the text containing tabs: {outline_1tab}")
    print(f"The ascending sorted text is: {outline_1tab.sort(Sort.ASCENDING)}")
    print(f"The descending sorted text is: {outline_1tab.sort(Sort.DESCENDING)}")

    try:
        print("Trying to parse the first bad outline:")
        outline_bad1 = initialise_outline("""
alpha
    epsilon
	iota
    theta
zeta
    beta
    delta
    gamma
    	kappa
        lambda
        mu""")
    except AssertionError as error:
        print(f"Error: {error}")

    try:
        print("Trying to parse the second bad outline:")
        outline_bad2 = initialise_outline("""
zeta
    beta
   gamma
        lambda
         kappa
        mu
    delta
alpha
    theta
    iota
    epsilon""")
    except AssertionError as error:
        print(f"Error: {error}")

if __name__ == "__main__":
    main()

