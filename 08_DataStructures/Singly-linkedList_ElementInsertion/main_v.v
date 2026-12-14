// Rosetta Code: Singly-linked list/Element insertion - https://rosettacode.org/wiki/Singly-linked_list/Element_insertion
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
@[heap]
struct Link {
	value string
mut:
	next &Link
}

fn new_link(value string) &Link {
	return &Link{
		value: value
		next: unsafe { nil }
	}
}

fn insert_after(mut at Link, mut fresh Link) {
	fresh.next = at.next
	at.next = fresh
}

fn render(head &Link) string {
	mut parts := []string{}
	mut cur := head
	for cur != unsafe { nil } {
		parts << cur.value
		cur = cur.next
	}
	return parts.join(' -> ')
}

fn main() {
	mut a := new_link('A')
	mut b := new_link('B')
	a.next = b
	println(render(a))
	mut c := new_link('C')
	insert_after(mut a, mut c)
	println(render(a))
	mut d := new_link('D')
	insert_after(mut b, mut d)
	println(render(a))
}
