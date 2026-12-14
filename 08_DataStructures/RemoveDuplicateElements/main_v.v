// Rosetta Code: Remove duplicate elements - https://rosettacode.org/wiki/Remove_duplicate_elements
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.

// An element is either an integer or a string (the shared data mixes both).
struct Item {
	is_str bool
	n      int
	s      string
}

fn num(n int) Item {
	return Item{false, n, ''}
}

fn str(s string) Item {
	return Item{true, 0, s}
}

fn main() {
	list := [num(1), num(2), num(3), str('a'), str('b'), str('c'), num(2), num(3), num(4), str('b'), str('c'), str('d')]
	println('[' + unique(list).map(if it.is_str { "'${it.s}'" } else { it.n.str() }).join(', ') + ']')
}


fn unique(list []Item) []Item {
	mut new_list := []Item{}
	for word in list {
		if new_list.any(it == word) == false {
			new_list << word
		}
	}
	return new_list
}
