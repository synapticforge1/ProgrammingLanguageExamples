// Rosetta Code: Tree from nesting levels - https://rosettacode.org/wiki/Tree_from_nesting_levels
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Python's pprint (width 9) is reproduced by format().
package main

import "core:fmt"
import "core:strings"

Node :: struct {
	leaf: bool,
	val:  int,
	kids: [dynamic]^Node,
}

new_node :: proc(leaf: bool, val: int) -> ^Node {
	n := new(Node)
	n.leaf = leaf
	n.val = val
	return n
}

// Python's to_tree: returns the index reached and the list built.
to_tree :: proc(x: []int, start, depth: int) -> (int, ^Node) {
	index := start
	so_far := new_node(false, 0)
	for index < len(x) {
		t := x[index]
		if t == depth {
			append(&so_far.kids, new_node(true, t))
		} else if t > depth {
			i, deeper := to_tree(x, index, depth + 1)
			index = i
			append(&so_far.kids, deeper)
		} else {
			index -= 1
			break
		}
		index += 1
	}
	return index, so_far
}

repr :: proc(n: ^Node, sb: ^strings.Builder) {
	if n.leaf {
		fmt.sbprintf(sb, "%d", n.val)
		return
	}
	strings.write_byte(sb, '[')
	for k, i in n.kids {
		if i > 0 {
			strings.write_string(sb, ", ")
		}
		repr(k, sb)
	}
	strings.write_byte(sb, ']')
}

repr_string :: proc(n: ^Node) -> string {
	sb := strings.builder_make()
	repr(n, &sb)
	return strings.to_string(sb)
}

// pprint's _format with width 9
format :: proc(n: ^Node, indent, allow: int, out: ^strings.Builder) {
	r := repr_string(n)
	if n.leaf || len(n.kids) == 0 || len(r) <= 9 - indent - allow {
		strings.write_string(out, r)
		return
	}
	strings.write_byte(out, '[')
	for k, i in n.kids {
		if i > 0 {
			strings.write_string(out, ",\n")
			strings.write_string(out, strings.repeat(" ", indent + 1))
		}
		a := 1
		if i == len(n.kids) - 1 {
			a = allow + 1
		}
		format(k, indent + 1, a, out)
	}
	strings.write_byte(out, ']')
}

main :: proc() {
	exercises := [][]int{
		{},
		{1, 2, 4},
		{3, 1, 3, 1},
		{1, 2, 3, 1},
		{3, 2, 1, 3},
		{3, 3, 3, 1, 1, 3, 3, 3},
	}
	for flat in exercises {
		flat_node := new_node(false, 0)
		for v in flat {
			append(&flat_node.kids, new_node(true, v))
		}
		_, nest := to_tree(flat, 0, 1)
		fmt.printfln("%s NESTS TO: %s", repr_string(flat_node), repr_string(nest))
		text := strings.builder_make()
		format(nest, 0, 0, &text)
		indented, _ := strings.replace_all(strings.to_string(text), "\n", "\n    ")
		fmt.printfln(" OR %s\n", indented)
	}
}
