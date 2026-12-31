# Rosetta Code: Ukkonen’s suffix tree construction - https://rosettacode.org/wiki/Ukkonen%E2%80%99s_suffix_tree_construction
# Written for this collection from the task description (Rosetta Code has no Python solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import sys
import time


class Node:
    __slots__ = ("children", "suffix_link", "start", "end", "suffix_index")

    def __init__(self, start, end, root):
        self.children = {}
        self.suffix_link = root
        self.start = start
        self.end = end  # a one-element list, so all leaves share leaf_end
        self.suffix_index = -1


class SuffixTree:
    def __init__(self, text):
        self.text = text
        self.size = len(text)
        self.leaf_end = [-1]
        self.root = Node(-1, [-1], None)
        self.active_node = self.root
        self.active_edge = -1
        self.active_length = 0
        self.remaining = 0
        self.last_new_node = None
        for i in range(self.size):
            self.extend(i)
        self.set_suffix_index_by_dfs(self.root, 0)

    def edge_length(self, n):
        if n is self.root:
            return 0
        return n.end[0] - n.start + 1

    def walk_down(self, curr):
        length = self.edge_length(curr)
        if self.active_length >= length:
            self.active_edge += length
            self.active_length -= length
            self.active_node = curr
            return True
        return False

    def extend(self, pos):
        text = self.text
        self.leaf_end[0] = pos
        self.remaining += 1
        self.last_new_node = None
        while self.remaining > 0:
            if self.active_length == 0:
                self.active_edge = pos
            edge_char = text[self.active_edge]
            nxt = self.active_node.children.get(edge_char)
            if nxt is None:
                self.active_node.children[edge_char] = Node(pos, self.leaf_end, self.root)
                if self.last_new_node is not None:
                    self.last_new_node.suffix_link = self.active_node
                    self.last_new_node = None
            else:
                if self.walk_down(nxt):
                    continue
                if text[nxt.start + self.active_length] == text[pos]:
                    if self.last_new_node is not None and self.active_node is not self.root:
                        self.last_new_node.suffix_link = self.active_node
                        self.last_new_node = None
                    self.active_length += 1
                    break
                split = Node(nxt.start, [nxt.start + self.active_length - 1], self.root)
                self.active_node.children[edge_char] = split
                split.children[text[pos]] = Node(pos, self.leaf_end, self.root)
                nxt.start += self.active_length
                split.children[text[nxt.start]] = nxt
                if self.last_new_node is not None:
                    self.last_new_node.suffix_link = split
                self.last_new_node = split
            self.remaining -= 1
            if self.active_node is self.root and self.active_length > 0:
                self.active_length -= 1
                self.active_edge = pos - self.remaining + 1
            elif self.active_node is not self.root:
                self.active_node = self.active_node.suffix_link

    def set_suffix_index_by_dfs(self, n, label_height):
        leaf = True
        for child in n.children.values():
            leaf = False
            self.set_suffix_index_by_dfs(child, label_height + self.edge_length(child))
        if leaf:
            n.suffix_index = self.size - label_height

    def do_traversal(self, n, label_height, best):
        # best = [max_height, substring_start_index]; children are visited in character order
        if n.suffix_index == -1:
            for key in sorted(n.children):
                child = n.children[key]
                self.do_traversal(child, label_height + self.edge_length(child), best)
        elif best[0] < label_height - self.edge_length(n):
            best[0] = label_height - self.edge_length(n)
            best[1] = n.suffix_index

    def longest_repeated_substring(self):
        best = [0, 0]
        self.do_traversal(self.root, 0, best)
        if best[0] == 0:
            return "No repeated substring"
        return self.text[best[1]:best[1] + best[0]]


def main():
    tests = [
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
    for test in tests:
        print(f"  {test} is: {SuffixTree(test).longest_repeated_substring()}")
    print()

    with open("rsc/piDigits.txt") as f:
        pi_digits = f.read().strip()
    for number in (1000, 10000, 100000):
        start = time.perf_counter()
        tree = SuffixTree(pi_digits[:number] + "$")
        result = tree.longest_repeated_substring()
        elapsed = time.perf_counter() - start
        print(f"  first {number} d.p. of Pi is: {result}")
        print(f"  (this took {elapsed * 1000:.0f}ms)", file=sys.stderr)
    print("\nTimings are written to stderr.")


main()
