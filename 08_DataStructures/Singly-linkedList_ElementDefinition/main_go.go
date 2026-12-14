// Rosetta Code: Singly-linked list/Element definition - https://rosettacode.org/wiki/Singly-linked_list/Element_definition
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "fmt"

type Ele struct {
	Data interface{}
	Next *Ele
}

func (e *Ele) Append(data interface{}) *Ele {
	if e.Next == nil {
		e.Next = &Ele{data, nil}
	} else {
		tmp := &Ele{data, e.Next}
		e.Next = tmp
	}
	return e.Next
}

func (e *Ele) String() string {
	return fmt.Sprintf("%v", e.Data)
}

func show(head *Ele) {
	for p := head; p != nil; p = p.Next {
		fmt.Print(p)
		if p.Next != nil {
			fmt.Print(" -> ")
		}
	}
	fmt.Println()
}

func main() {
	head := &Ele{1, nil}
	head.Append(2).Append(3)
	show(head)
	head.Next.Data = 20 // the data member is mutable
	show(head)
	head.Next = head.Next.Next // so is the link: unlink the middle element
	show(head)
}
