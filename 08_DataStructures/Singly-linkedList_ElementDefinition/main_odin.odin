// Rosetta Code: Singly-linked list/Element definition - https://rosettacode.org/wiki/Singly-linked_list/Element_definition
// Based on the Rosetta Code Odin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "core:fmt"

Node :: struct {
	data: int,
	next: ^Node,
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
	n3 := Node{3, nil}
	n2 := Node{2, &n3}
	n1 := Node{1, &n2}
	show(&n1)
	n1.next.data = 20 // the data member is mutable
	show(&n1)
	n1.next = n1.next.next // so is the link: unlink the middle element
	show(&n1)
}
