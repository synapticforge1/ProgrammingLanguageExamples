// Rosetta Code: Singly-linked list/Traversal - https://rosettacode.org/wiki/Singly-linked_list/Traversal
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// A singly-linked list in an arena (next = arena index, -1 ends the list),
// traversed with an explicit cursor loop.
struct Node {
	value string
	next  int
}

fn traverse(arena []Node, head int) []string {
	mut out := []string{}
	mut cur := head
	for cur != -1 {
		out << arena[cur].value
		cur = arena[cur].next
	}
	return out
}

fn main() {
	values := ['big', 'fjords', 'vex', 'quick', 'waltz', 'nymph']
	mut arena := []Node{}
	for i, v in values {
		next := if i + 1 < values.len { i + 1 } else { -1 }
		arena << Node{
			value: v
			next: next
		}
	}
	println(traverse(arena, 0).join(' -> '))
}
