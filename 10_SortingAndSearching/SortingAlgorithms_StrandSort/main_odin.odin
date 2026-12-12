// Rosetta Code: Sorting algorithms/Strand sort - https://rosettacode.org/wiki/Sorting_algorithms/Strand_sort
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

Node :: struct {
	v:    int,
	next: ^Node,
}

SList :: struct {
	head, tail: ^Node,
}

push :: proc(l: ^SList, e: ^Node) {
	if l.head == nil {l.head = e}
	if l.tail != nil {l.tail.next = e}
	l.tail = e
}

removehead :: proc(l: ^SList) -> ^Node {
	e := l.head
	if e != nil {
		l.head = e.next
		e.next = nil
	}
	return e
}

join :: proc(a, b: ^SList) {
	push(a, b.head)
	a.tail = b.tail
}

merge :: proc(a, b: ^SList) {
	r: SList
	for a.head != nil && b.head != nil {
		push(&r, removehead(a if a.head.v <= b.head.v else b))
	}
	join(&r, a if a.head != nil else b)
	a^ = r
	b.head = nil
	b.tail = nil
}

sort :: proc(ar: []int) {
	n := len(ar)
	all := make([]Node, n)
	defer delete(all)

	// array to list
	for i in 0 ..< n {
		all[i].v = ar[i]
		all[i].next = &all[i + 1] if i < n - 1 else nil
	}

	list := SList{&all[0], &all[n - 1]}
	rem, strand, res: SList

	for list.head != nil {
		rem.head = nil
		rem.tail = nil
		for {
			e := removehead(&list)
			if e == nil {break}
			push(&strand if (strand.head == nil || e.v >= strand.tail.v) else &rem, e)
		}
		merge(&res, &strand)
		list = rem
	}

	// list to array
	i := 0
	for res.head != nil {
		ar[i] = res.head.v
		i += 1
		res.head = res.head.next
	}
}

show :: proc(x: []int) {
	for v, i in x {
		if i > 0 {fmt.print(" ")}
		fmt.print(v)
	}
	fmt.println()
}

main :: proc() {
	x := [?]int{4, 65, 2, -31, 0, 99, 2, 83, 782, 1}
	show(x[:])
	sort(x[:])
	show(x[:])
}
