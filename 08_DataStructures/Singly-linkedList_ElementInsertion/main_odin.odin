// Rosetta Code: Singly-linked list/Element insertion - https://rosettacode.org/wiki/Singly-linked_list/Element_insertion
// Based on the Rosetta Code Odin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "core:fmt"

Node :: struct {
	data: rune,
	next: ^Node,
}

insert_after :: proc(node, new_node: ^Node) {
	new_node.next = node.next
	node.next = new_node
}

show :: proc(head: ^Node) {
	for p := head; p != nil; p = p.next {
		fmt.print(p.data)
		if p.next != nil {
			fmt.print(" -> ")
		}
	}
	fmt.println()
}

main :: proc() {
	a := new(Node)
	a.data = 'A'

	b := new(Node)
	b.data = 'B'

	c := new(Node)
	c.data = 'C'

	d := new(Node)
	d.data = 'D'

	insert_after(a, b) // A -> B
	show(a)
	insert_after(a, c) // A -> C -> B
	show(a)
	insert_after(b, d) // A -> C -> B -> D
	show(a)

	assert(a.data == 'A')
	assert(a.next.data == 'C')
	assert(a.next.next.data == 'B')
	assert(a.next.next.next.data == 'D')
}
