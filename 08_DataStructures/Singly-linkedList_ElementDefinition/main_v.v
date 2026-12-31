// Rosetta Code: Singly-linked list/Element definition - https://rosettacode.org/wiki/Singly-linked_list/Element_definition
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
struct Node[T] {
mut:
	data T
	next ?&Node[T]
}

// method override of built-in `str()`
fn (n Node[T]) str() string {
	mut result := n.data.str()
	mut current := n.next
	for current != none {
		result += " -> ${current or {continue}.data.str()}"
		current = current or {continue}.next
	}
	return result
}

fn main() {
	// Note (V 0.5.3): the compiler rejects ?&Node[int]{...} here, so a plain &Node[int]{...} is given for the ?&Node field.
	mut n := Node[int]{1, &Node[int]{2, &Node[int]{3, none}}}
	println(n.str())
	mut second := n.next or { return }
	second.data = 20 // the data member is mutable
	println(n.str())
	n.next = second.next // so is the link: unlink the middle element
	println(n.str())
}
