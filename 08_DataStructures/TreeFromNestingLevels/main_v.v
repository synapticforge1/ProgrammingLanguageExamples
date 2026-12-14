// Rosetta Code: Tree from nesting levels - https://rosettacode.org/wiki/Tree_from_nesting_levels
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Python's pprint (width 9) is reproduced by format().
// Given levels like [1, 2, 4], builds the nested-list tree where
// each value sits at its nesting depth: [1, [2, [[4]]]]. Nodes
// live in an arena (children are arena indices), so the result is
// a real reusable tree structure, rendered back to nested-list
// form for display. A stack holds the open list at each depth:
// deeper levels push new sublists onto the current list, shallower
// levels pop back before appending.

struct Node {
mut:
	value    int
	is_value bool
	children []int
}

fn new_list(mut nodes []Node) int {
	nodes << Node{is_value: false}
	return nodes.len - 1
}

fn build_tree(levels []int) []Node {
	mut nodes := []Node{}
	root := new_list(mut nodes)
	mut stack := [root]
	for idx, level in levels {
		for stack.len > level {
			stack.pop()
		}
		for stack.len < level {
			child := new_list(mut nodes)
			nodes[stack[stack.len - 1]].children << child
			stack << child
		}
		nodes << Node{
			value:    levels[idx]
			is_value: true
		}
		nodes[stack[stack.len - 1]].children << nodes.len - 1
	}
	return nodes
}

fn render(nodes []Node, idx int) string {
	node := nodes[idx]
	if node.is_value {
		return node.value.str()
	}
	mut parts := []string{}
	for c in node.children {
		parts << render(nodes, c)
	}
	return '[' + parts.join(', ') + ']'
}

// pprint's _format with width 9
fn format(nodes []Node, idx int, indent int, allow int) string {
	r := render(nodes, idx)
	node := nodes[idx]
	if node.is_value || node.children.len == 0 || r.len <= 9 - indent - allow {
		return r
	}
	mut parts := []string{}
	for i, c in node.children {
		a := if i == node.children.len - 1 { allow + 1 } else { 1 }
		parts << format(nodes, c, indent + 1, a)
	}
	return '[' + parts.join(',\n' + ' '.repeat(indent + 1)) + ']'
}

fn main() {
	inputs := [
		[]int{},
		[1, 2, 4],
		[3, 1, 3, 1],
		[1, 2, 3, 1],
		[3, 2, 1, 3],
		[3, 3, 3, 1, 1, 3, 3, 3],
	]
	for input in inputs {
		tree := build_tree(input)
		println('${input} NESTS TO: ${render(tree, 0)}')
		println(' OR ${format(tree, 0, 0, 0).replace('\n', '\n    ')}\n')
	}
}
