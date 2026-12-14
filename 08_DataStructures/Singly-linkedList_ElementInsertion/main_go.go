// Rosetta Code: Singly-linked list/Element insertion - https://rosettacode.org/wiki/Singly-linked_list/Element_insertion
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "fmt"

type Ele struct {
	Data interface{}
	Next *Ele
}

func (e *Ele) insert(data interface{}) {
	if e == nil {
		panic("attept to modify nil")
	}
	e.Next = &Ele{data, e.Next}
}

func (e *Ele) printList() {
	if e == nil {
		fmt.Println(nil)
		return
	}
	fmt.Printf("%v", e.Data)
	for {
		e = e.Next
		if e == nil {
			fmt.Println()
			return
		}
		fmt.Print(" -> ", e.Data)
	}
}

func main() {
	h := &Ele{"A", &Ele{"B", nil}}
	b := h.Next
	h.printList()
	h.insert("C")
	h.printList()
	b.insert("D")
	h.printList()
}
