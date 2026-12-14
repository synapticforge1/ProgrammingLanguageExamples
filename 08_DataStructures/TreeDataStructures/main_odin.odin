// Rosetta Code: Tree datastructures - https://rosettacode.org/wiki/Tree_datastructures
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

// nest form: a name and a (possibly empty) list of child nodes
Node :: struct {
	name:     string,
	children: [dynamic]^Node,
}

// indent form: an ordered list of (depth, name)
Item :: struct {
	depth: int,
	name:  string,
}

new_node :: proc(name: string, kids: ..^Node) -> ^Node {
	n := new(Node)
	n.name = name
	for k in kids {
		append(&n.children, k)
	}
	return n
}

to_indent :: proc(node: ^Node, depth: int, flat: ^[dynamic]Item) {
	append(flat, Item{depth, node.name})
	for child in node.children {
		to_indent(child, depth + 1, flat)
	}
}

// Consumes the items at this depth from pos^ on, adding them (and their descendants) to parent.
to_nest :: proc(flat: []Item, pos: ^int, depth: int, parent: ^Node) {
	for pos^ < len(flat) && flat[pos^].depth == depth {
		child := new_node(flat[pos^].name)
		pos^ += 1
		append(&parent.children, child)
		to_nest(flat, pos, depth + 1, child)
	}
}

// Python repr of a nest node: ('name', [child, ...])
repr_node :: proc(n: ^Node) -> string {
	return fmt.tprintf("('%s', %s)", n.name, repr_list(n.children[:]))
}

repr_list :: proc(kids: []^Node) -> string {
	sb := strings.builder_make(context.temp_allocator)
	strings.write_string(&sb, "[")
	for k, i in kids {
		if i > 0 {
			strings.write_string(&sb, ", ")
		}
		strings.write_string(&sb, repr_node(k))
	}
	strings.write_string(&sb, "]")
	return strings.to_string(sb)
}

// pprint with width 25: break what does not fit
pp :: proc(n: ^Node, indent: int, allow: int) -> string {
	r := repr_node(n)
	if len(r) <= 25 - indent - allow {
		return r
	}
	pad := strings.repeat(" ", indent + 1, context.temp_allocator)
	return fmt.tprintf("('%s',\n%s%s)", n.name, pad, pp_list(n.children[:], indent + 1, allow + 1))
}

pp_list :: proc(kids: []^Node, indent: int, allow: int) -> string {
	r := repr_list(kids)
	if len(r) <= 25 - indent - allow {
		return r
	}
	sep := fmt.tprintf(",\n%s", strings.repeat(" ", indent + 1, context.temp_allocator))
	sb := strings.builder_make(context.temp_allocator)
	strings.write_string(&sb, "[")
	for k, i in kids {
		if i > 0 {
			strings.write_string(&sb, sep)
		}
		strings.write_string(&sb, pp(k, indent + 1, allow + 1 if i == len(kids) - 1 else 1))
	}
	strings.write_string(&sb, "]")
	return strings.to_string(sb)
}

pp_indent :: proc(flat: []Item) -> string {
	one := strings.builder_make(context.temp_allocator)
	many := strings.builder_make(context.temp_allocator)
	strings.write_string(&one, "[")
	strings.write_string(&many, "[")
	for it, i in flat {
		item := fmt.tprintf("(%d, '%s')", it.depth, it.name)
		if i > 0 {
			strings.write_string(&one, ", ")
			strings.write_string(&many, ",\n ")
		}
		strings.write_string(&one, item)
		strings.write_string(&many, item)
	}
	strings.write_string(&one, "]")
	strings.write_string(&many, "]")
	if strings.builder_len(one) <= 25 {
		return strings.to_string(one)
	}
	return strings.to_string(many)
}

same :: proc(a, b: ^Node) -> bool {
	if a.name != b.name || len(a.children) != len(b.children) {
		return false
	}
	for i in 0 ..< len(a.children) {
		if !same(a.children[i], b.children[i]) {
			return false
		}
	}
	return true
}

main :: proc() {
	fmt.println("Start Nest format:")
	nest := new_node(
		"RosettaCode",
		new_node("rocks", new_node("code"), new_node("comparison"), new_node("wiki")),
		new_node("mocks", new_node("trolling")),
	)
	fmt.println(pp(nest, 0, 0))

	fmt.println("\n... To Indent format:")
	as_ind: [dynamic]Item
	to_indent(nest, 0, &as_ind)
	fmt.println(pp_indent(as_ind[:]))

	fmt.println("\n... To Nest format:")
	root := new_node(as_ind[0].name)
	pos := 1
	to_nest(as_ind[:], &pos, 1, root)
	fmt.println(pp(root, 0, 0))

	if !same(nest, root) {
		fmt.println("Whoops round-trip issues")
	}
}
