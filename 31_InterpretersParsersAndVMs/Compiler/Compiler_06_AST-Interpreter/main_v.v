// Rosetta Code: Compiler/AST interpreter - https://rosettacode.org/wiki/Compiler/AST_interpreter
// Transliterated from main_c.c (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import os

const nd_ident = 0
const nd_string = 1
const nd_integer = 2
const nd_sequence = 3
const nd_if = 4
const nd_prtc = 5
const nd_prts = 6
const nd_prti = 7
const nd_while = 8
const nd_assign = 9
const nd_negate = 10
const nd_not = 11
const nd_mul = 12
const nd_div = 13
const nd_mod = 14
const nd_add = 15
const nd_sub = 16
const nd_lss = 17
const nd_leq = 18
const nd_gtr = 19
const nd_geq = 20
const nd_eql = 21
const nd_neq = 22
const nd_and = 23
const nd_or = 24

// Ordered like the node type numbers above
const names = ['Identifier', 'String', 'Integer', 'Sequence', 'If', 'Prtc', 'Prts', 'Prti', 'While',
	'Assign', 'Negate', 'Not', 'Multiply', 'Divide', 'Mod', 'Add', 'Subtract', 'Less', 'LessEqual',
	'Greater', 'GreaterEqual', 'Equal', 'NotEqual', 'And', 'Or']

struct Tree {
	node_type int
	left      &Tree = unsafe { nil }
	right     &Tree = unsafe { nil }
	value     int
}

struct State {
mut:
	string_pool   []string
	global_names  []string
	global_values []int
	lines         []string
	line_no       int
	out           []u8
}

fn (mut s State) fail(msg string) {
	print(s.out.bytestr())
	println('error: ${msg}')
	exit(1)
}

fn b2i(b bool) int {
	return if b { 1 } else { 0 }
}

fn (mut s State) interp(x &Tree) int { // interpret the parse tree
	if isnil(x) {
		return 0
	}
	match x.node_type {
		nd_integer {
			return x.value
		}
		nd_ident {
			return s.global_values[x.value]
		}
		nd_string {
			return x.value
		}
		nd_assign {
			v := s.interp(x.right)
			s.global_values[x.left.value] = v
			return v
		}
		nd_add {
			return s.interp(x.left) + s.interp(x.right)
		}
		nd_sub {
			return s.interp(x.left) - s.interp(x.right)
		}
		nd_mul {
			return s.interp(x.left) * s.interp(x.right)
		}
		nd_div {
			return s.interp(x.left) / s.interp(x.right)
		}
		nd_mod {
			return s.interp(x.left) % s.interp(x.right)
		}
		nd_lss {
			return b2i(s.interp(x.left) < s.interp(x.right))
		}
		nd_gtr {
			return b2i(s.interp(x.left) > s.interp(x.right))
		}
		nd_leq {
			return b2i(s.interp(x.left) <= s.interp(x.right))
		}
		nd_geq {
			return b2i(s.interp(x.left) >= s.interp(x.right))
		}
		nd_eql {
			return b2i(s.interp(x.left) == s.interp(x.right))
		}
		nd_neq {
			return b2i(s.interp(x.left) != s.interp(x.right))
		}
		nd_and {
			return b2i(s.interp(x.left) != 0 && s.interp(x.right) != 0)
		}
		nd_or {
			return b2i(s.interp(x.left) != 0 || s.interp(x.right) != 0)
		}
		nd_negate {
			return -s.interp(x.left)
		}
		nd_not {
			return b2i(s.interp(x.left) == 0)
		}
		nd_if {
			if s.interp(x.left) != 0 {
				s.interp(x.right.left)
			} else {
				s.interp(x.right.right)
			}
			return 0
		}
		nd_while {
			for s.interp(x.left) != 0 {
				s.interp(x.right)
			}
			return 0
		}
		nd_prtc {
			s.out << u8(s.interp(x.left))
			return 0
		}
		nd_prti {
			s.out << s.interp(x.left).str().bytes()
			return 0
		}
		nd_prts {
			s.out << s.string_pool[s.interp(x.left)].bytes()
			return 0
		}
		nd_sequence {
			s.interp(x.left)
			s.interp(x.right)
			return 0
		}
		else {
			s.fail('interp: unknown tree type ${x.node_type}')
		}
	}
	return 0
}

fn (mut s State) get_enum_value(name string) int {
	i := names.index(name)
	if i < 0 {
		s.fail('Unknown token ${name}')
	}
	return i
}

fn (mut s State) fetch_string_offset(st string) int {
	mut b := []u8{}
	t := st.bytes()
	mut i := 1
	for i < t.len - 1 {
		if t[i] == `\\` && i + 2 < t.len && t[i + 1] == `n` {
			b << u8(`\n`)
			i++
		} else if t[i] == `\\` && i + 2 < t.len && t[i + 1] == `\\` {
			b << u8(`\\`)
			i++
		} else {
			b << t[i]
		}
		i++
	}
	str := b.bytestr()
	idx := s.string_pool.index(str)
	if idx >= 0 {
		return idx
	}
	s.string_pool << str
	return s.string_pool.len - 1
}

fn (mut s State) fetch_var_offset(name string) int {
	idx := s.global_names.index(name)
	if idx >= 0 {
		return idx
	}
	s.global_names << name
	s.global_values << 0
	return s.global_names.len - 1
}

fn (mut s State) load_ast() &Tree {
	if s.line_no >= s.lines.len {
		return unsafe { nil }
	}
	yytext := s.lines[s.line_no].trim_right(' \t\r\n')
	s.line_no++

	// get first token
	tok := yytext.split(' ')[0]
	if tok[0] == `;` {
		return unsafe { nil }
	}
	node_type := s.get_enum_value(tok)

	// if there is extra data, get it
	p := yytext[tok.len..].trim_space()
	if p.len > 0 {
		mut n := 0
		match node_type {
			nd_ident { n = s.fetch_var_offset(p) }
			nd_integer { n = p.int() }
			nd_string { n = s.fetch_string_offset(p) }
			else { s.fail('Unknown node type: ${p}') }
		}
		return &Tree{
			node_type: node_type
			value: n
		}
	}

	left := s.load_ast()
	right := s.load_ast()
	return &Tree{
		node_type: node_type
		left: left
		right: right
	}
}

fn main() {
	fname := if os.args.len > 1 { os.args[1] } else { 'rsc/input.txt' }
	mut s := State{}
	text := os.read_file(fname) or {
		s.fail("Can't open ${fname}")
		return
	}
	s.lines = text.split('\n')
	root := s.load_ast()
	s.interp(root)
	print(s.out.bytestr())
}
