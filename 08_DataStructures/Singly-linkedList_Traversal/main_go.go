// Rosetta Code: Singly-linked list/Traversal - https://rosettacode.org/wiki/Singly-linked_list/Traversal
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

func main() {
	start := &Ele{"big", nil}
	end := start.Append("fjords")
	end = end.Append("vex")
	end = end.Append("quick")
	end = end.Append("waltz")
	end = end.Append("nymph")
	for iter := start; iter != nil; iter = iter.Next {
		fmt.Print(iter)
		if iter.Next != nil {
			fmt.Print(" -> ")
		}
	}
	fmt.Println()
}
