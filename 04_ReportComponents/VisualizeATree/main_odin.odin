// Rosetta Code: Visualize a tree - https://rosettacode.org/wiki/Visualize_a_tree
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:slice"

Node :: struct {
	value: int,
	kids:  []Node, // empty for a leaf
}

leaf :: proc(v: int) -> Node {
	return Node{value = v}
}

branch :: proc(kids: ..Node) -> Node {
	return Node{kids = slice.clone(kids)}
}

flat :: proc(t: Node) {
	if len(t.kids) == 0 {
		fmt.print(t.value)
		return
	}
	fmt.print("(")
	for k, i in t.kids {
		if i > 0 {
			fmt.print(", ")
		}
		flat(k)
	}
	fmt.print(")")
}

// A tuple prints "(", its elements one per line at one column further in, and ")".
tree :: proc(t: Node, indent: int) {
	if len(t.kids) == 0 {
		fmt.print(t.value)
		return
	}
	fmt.print("(")
	for k, i in t.kids {
		if i > 0 {
			fmt.print(",\n")
			for _ in 0 ..< indent + 1 {
				fmt.print(" ")
			}
		}
		tree(k, indent + 1)
	}
	fmt.print(")")
}

main :: proc() {
	trees := []Node{
		branch(leaf(1), leaf(2), leaf(3), leaf(4), leaf(5), leaf(6), leaf(7), leaf(8)),
		branch(leaf(1), branch(branch(leaf(2), leaf(3)), branch(leaf(4), branch(leaf(5), branch(branch(leaf(6), leaf(7)), leaf(8)))))),
		branch(branch(branch(branch(leaf(1), leaf(2)), leaf(3)), leaf(4)), leaf(5), leaf(6), leaf(7), leaf(8)),
	}
	for t in trees {
		fmt.print("\nTree ")
		flat(t)
		fmt.print(" can be pprint'd as:\n")
		tree(t, 0)
		fmt.print("\n")
	}
}
