// Rosetta Code: Visualize a tree - https://rosettacode.org/wiki/Visualize_a_tree
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
struct Node {
	value int
	kids  []Node // empty for a leaf
}

fn l(v int) Node {
	return Node{
		value: v
	}
}

fn t(kids ...Node) Node {
	return Node{
		kids: kids
	}
}

fn flat(n Node) string {
	if n.kids.len == 0 {
		return n.value.str()
	}
	return '(' + n.kids.map(flat(it)).join(', ') + ')'
}

// A tuple prints "(", its elements one per line at one column further in, and ")".
fn pprint(n Node, indent int) string {
	if n.kids.len == 0 {
		return n.value.str()
	}
	sep := ',\n' + ' '.repeat(indent + 1)
	return '(' + n.kids.map(pprint(it, indent + 1)).join(sep) + ')'
}

fn main() {
	trees := [
		t(l(1), l(2), l(3), l(4), l(5), l(6), l(7), l(8)),
		t(l(1), t(t(l(2), l(3)), t(l(4), t(l(5), t(t(l(6), l(7)), l(8)))))),
		t(t(t(t(l(1), l(2)), l(3)), l(4)), l(5), l(6), l(7), l(8)),
	]
	for tree in trees {
		println("\nTree ${flat(tree)} can be pprint'd as:")
		println(pprint(tree, 0))
	}
}
