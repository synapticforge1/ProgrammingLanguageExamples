// Rosetta Code: Tree datastructures - https://rosettacode.org/wiki/Tree_datastructures
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Two representations of the same ordered tree and conversions
// between them. Nest form: a Node holding a name and a list of
// child Nodes. Indent form: a flat list of (level, name) rows.
// The example tree is encoded in nest form, transformed to indent
// form, back to nest form, and the initial and final nests are compared.

struct Node {
	name string
mut:
	children []&Node
}

// Python repr of the nest form: ('name', [child, ...])
fn nest_str(n &Node) string {
	return "('${n.name}', ${list_str(n.children)})"
}

fn list_str(cs []&Node) string {
	mut parts := []string{}
	for c in cs {
		parts << nest_str(c)
	}
	return '[' + parts.join(', ') + ']'
}

// pprint with width 25: break what does not fit
fn pp_nest(n &Node, indent int, allow int) string {
	r := nest_str(n)
	if r.len <= 25 - indent - allow {
		return r
	}
	return "('${n.name}',\n" + ' '.repeat(indent + 1) + pp_list(n.children, indent + 1, allow + 1) + ')'
}

fn pp_list(cs []&Node, indent int, allow int) string {
	r := list_str(cs)
	if r.len <= 25 - indent - allow {
		return r
	}
	mut parts := []string{}
	for i, c in cs {
		parts << pp_nest(c, indent + 1, if i == cs.len - 1 { allow + 1 } else { 1 })
	}
	return '[' + parts.join(',\n' + ' '.repeat(indent + 1)) + ']'
}

struct IndentRow {
	level int
	name  string
}

fn to_indent(n &Node, level int, mut rows []IndentRow) {
	rows << IndentRow{
		level: level
		name: n.name
	}
	for c in n.children {
		to_indent(c, level + 1, mut rows)
	}
}

fn indent_print(rows []IndentRow) {
	mut items := []string{}
	for r in rows {
		items << "(${r.level}, '${r.name}')"
	}
	one := '[' + items.join(', ') + ']'
	if one.len <= 25 {
		println(one)
	} else {
		println('[' + items.join(',\n ') + ']')
	}
}

// rebuild a tree from indent rows with a stack of open parents
fn from_indent(rows []IndentRow) &Node {
	mut root := &Node{
		name: rows[0].name
	}
	mut stack := [root]
	for row in rows[1..] {
		node := &Node{
			name: row.name
		}
		for stack.len > row.level {
			stack.pop()
		}
		stack[stack.len - 1].children << node
		stack << node
	}
	return root
}

fn main() {
	code := &Node{
		name: 'code'
	}
	comparison := &Node{
		name: 'comparison'
	}
	wiki := &Node{
		name: 'wiki'
	}
	rocks := &Node{
		name: 'rocks'
		children: [code, comparison, wiki]
	}
	trolling := &Node{
		name: 'trolling'
	}
	mocks := &Node{
		name: 'mocks'
		children: [trolling]
	}
	root := &Node{
		name: 'RosettaCode'
		children: [rocks, mocks]
	}
	initial_nest := nest_str(root)
	println('Start Nest format:')
	println(pp_nest(root, 0, 0))
	mut rows := []IndentRow{}
	to_indent(root, 0, mut rows)
	println('')
	println('... To Indent format:')
	indent_print(rows)
	rebuilt := from_indent(rows)
	final_nest := nest_str(rebuilt)
	println('')
	println('... To Nest format:')
	println(pp_nest(rebuilt, 0, 0))
	if initial_nest != final_nest {
		println('Whoops round-trip issues')
	}
}
