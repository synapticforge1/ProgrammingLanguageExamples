# Rosetta Code: Tree traversal - https://rosettacode.org/wiki/Tree_traversal
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no recursive value types here, so the tree is parallel lists linked by index (-1 = none).


struct Tree(Copyable, Movable):
    var data: List[Int]
    var left: List[Int]
    var right: List[Int]

    def __init__(out self):
        self.data = []
        self.left = []
        self.right = []

    def add(mut self, value: Int, left: Int, right: Int) -> Int:
        self.data.append(value)
        self.left.append(left)
        self.right.append(right)
        return len(self.data) - 1


def dfs(order: String, tree: Tree, node: Int, mut out: String):
    if node < 0:
        return
    for action in order.codepoint_slices():
        if action == "N":
            out += String(tree.data[node]) + " "
        elif action == "L":
            dfs(order, tree, tree.left[node], out)
        elif action == "R":
            dfs(order, tree, tree.right[node], out)


def level_order(tree: Tree, root: Int) -> List[Int]:
    var queue: List[Int] = [root]
    var i = 0
    while i < len(queue):
        var n = queue[i]
        i += 1
        if tree.left[n] >= 0:
            queue.append(tree.left[n])
        if tree.right[n] >= 0:
            queue.append(tree.right[n])
    return queue^


def pad(name: String, width: Int) -> String:
    var s = name
    while s.byte_length() < width:
        s = " " + s
    return s


def main():
    var tree = Tree()
    var n7 = tree.add(7, -1, -1)
    var n4 = tree.add(4, n7, -1)
    var n5 = tree.add(5, -1, -1)
    var n2 = tree.add(2, n4, n5)
    var n8 = tree.add(8, -1, -1)
    var n9 = tree.add(9, -1, -1)
    var n6 = tree.add(6, n8, n9)
    var n3 = tree.add(3, n6, -1)
    var root = tree.add(1, n2, n3)

    var out = String()
    dfs("NLR", tree, root, out)
    print(pad("preorder", 10) + ": " + out)
    out = String()
    dfs("LNR", tree, root, out)
    print(pad("inorder", 10) + ": " + out)
    out = String()
    dfs("LRN", tree, root, out)
    print(pad("postorder", 10) + ": " + out)

    var levels = level_order(tree, root)
    out = String()
    for v in levels:
        out += String(tree.data[v]) + " "
    print(pad("levelorder", 10) + ": " + out)

    print()
    print("The generalisation of function dfs allows:")
    out = String()
    dfs("RLN", tree, root, out)
    print(pad("reverse_preorder", 20) + ": " + out)
    print("The generalisation of function ls allows:")
    out = String()
    for i in range(len(levels) - 1, -1, -1):
        out += String(tree.data[levels[i]]) + " "
    print(pad("bottom_up_order", 20) + ": " + out)
