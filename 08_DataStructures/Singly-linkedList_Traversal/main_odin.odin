// Rosetta Code: Singly-linked list/Traversal - https://rosettacode.org/wiki/Singly-linked_list/Traversal
// Based on the Rosetta Code Odin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "core:fmt"

Node :: struct {
	data: string,
	next: ^Node,
}

insert_after :: proc(node, new_node: ^Node) {
  new_node.next = node.next
  node.next = new_node
}

main :: proc() {
  a := new(Node)
  a.data = "big"

  words := [?]string{"fjords", "vex", "quick", "waltz", "nymph"}
  last := a
  for w in words {
    n := new(Node)
    n.data = w
    insert_after(last, n)
    last = n
  }

  for n := a; n != nil; n = n.next {
	  fmt.print(n.data)
	  if n.next != nil {
		  fmt.print(" -> ")
	  }
  }
  fmt.println()

  for n := a; n != nil; {
    next := n.next
    free(n)
    n = next
  }
}
