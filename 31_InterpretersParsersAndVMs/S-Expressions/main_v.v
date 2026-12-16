// Rosetta Code: S-expressions - https://rosettacode.org/wiki/S-expressions
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// S-expressions: a reader and writer for S-expressions with quoted
// strings, symbols, integers and floats. Nodes live in an arena so the
// tree needs no pointers; the writer re-quotes any string that contains
// whitespace or parentheses.
enum Kind {
	list
	sym
	str
	integer
	real
}

struct Node {
	kind     Kind
	text     string // atom text (symbols/numbers) or string contents
	children []int  // arena indices for lists
}

struct Parser {
	src string
mut:
	pos   int
	arena []Node
}

fn (mut p Parser) skip_ws() {
	for p.pos < p.src.len && p.src[p.pos].is_space() {
		p.pos++
	}
}

fn (mut p Parser) parse_expr() int {
	p.skip_ws()
	if p.src[p.pos] == `(` {
		p.pos++
		mut kids := []int{}
		for {
			p.skip_ws()
			if p.src[p.pos] == `)` {
				p.pos++
				break
			}
			kids << p.parse_expr()
		}
		p.arena << Node{
			kind: .list
			children: kids
		}
		return p.arena.len - 1
	}
	if p.src[p.pos] == `"` {
		p.pos++
		start := p.pos
		for p.src[p.pos] != `"` {
			p.pos++
		}
		text := p.src[start..p.pos]
		p.pos++
		p.arena << Node{
			kind: .str
			text: text
		}
		return p.arena.len - 1
	}
	start := p.pos
	for p.pos < p.src.len && !p.src[p.pos].is_space() && p.src[p.pos] != `(` && p.src[p.pos] != `)` {
		p.pos++
	}
	tok := p.src[start..p.pos]
	kind := classify(tok)
	p.arena << Node{
		kind: kind
		text: tok
	}
	return p.arena.len - 1
}

fn classify(tok string) Kind {
	mut is_int := true
	mut is_real := true
	mut digits := 0
	for i, c in tok {
		if c.is_digit() {
			digits++
		} else if i == 0 && (c == `-` || c == `+`) {
		} else if c == `.` && is_real {
			is_int = false
		} else {
			is_int = false
			is_real = false
		}
	}
	if digits == 0 {
		return .sym
	}
	if is_int {
		return .integer
	}
	if is_real {
		return .real
	}
	return .sym
}

fn write_node(arena []Node, idx int) string {
	n := arena[idx]
	match n.kind {
		.list {
			mut parts := []string{}
			for c in n.children {
				parts << write_node(arena, c)
			}
			return '(' + parts.join(' ') + ')'
		}
		.str {
			if n.text.contains(' ') || n.text.contains('(') || n.text.contains(')') || n.text == '' {
				return '"${n.text}"'
			}
			return n.text
		}
		else {
			return n.text
		}
	}
}

// The parsed list as Python prints it: strings and symbols in single quotes, numbers bare.
fn repr_node(arena []Node, idx int) string {
	n := arena[idx]
	match n.kind {
		.list {
			mut parts := []string{}
			for c in n.children {
				parts << repr_node(arena, c)
			}
			return '[' + parts.join(', ') + ']'
		}
		.integer, .real {
			return n.text
		}
		else {
			return "'${n.text}'"
		}
	}
}

fn main() {
	input := ' ( ( data "quoted data" 123 4.5)\n         (data (123 (4.5) "(more" "data)")))'
	mut p := Parser{
		src: input
	}
	root := p.parse_expr()
	println("Input S-expression: '" + input.replace('\n', '\\n') + "'")
	println('')
	println('Parsed to Python: ' + repr_node(p.arena, root))
	println('')
	println("Then back to: '" + write_node(p.arena, root) + "'")
}
