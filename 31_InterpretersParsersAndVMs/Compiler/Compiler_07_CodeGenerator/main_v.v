// Rosetta Code: Compiler/code generator - https://rosettacode.org/wiki/Compiler/code_generator
// Transliterated from main_py.py (Rosetta Code has no V solution). The tree is a node array with index links (-1 is none). Task text: GFDL 1.3. See ATTRIBUTION.md.
import os

const op_fetch = 0
const op_store = 1
const op_push = 2
const op_add = 3
const op_sub = 4
const op_mul = 5
const op_div = 6
const op_mod = 7
const op_lt = 8
const op_gt = 9
const op_le = 10
const op_ge = 11
const op_eq = 12
const op_ne = 13
const op_and = 14
const op_or = 15
const op_neg = 16
const op_not = 17
const op_jmp = 18
const op_jz = 19
const op_prtc = 20
const op_prts = 21
const op_prti = 22
const op_halt = 23

const op_names = ['fetch', 'store', 'push', 'add', 'sub', 'mul', 'div', 'mod', 'lt', 'gt', 'le', 'ge',
	'eq', 'ne', 'and', 'or', 'neg', 'not', 'jmp', 'jz', 'prtc', 'prts', 'prti', 'halt']

struct Node {
	kind  string
	left  int
	right int
	value string
}

struct Gen {
mut:
	nodes       []Node
	code        []int
	string_pool []string
	globals     []string
	lines       []string
	pos         int
}

fn all_syms() map[string]string {
	return {
		'Identifier':   'Ident'
		'String':       'String'
		'Integer':      'Integer'
		'Sequence':     'Sequence'
		'If':           'If'
		'Prtc':         'Prtc'
		'Prts':         'Prts'
		'Prti':         'Prti'
		'While':        'While'
		'Assign':       'Assign'
		'Negate':       'Negate'
		'Not':          'Not'
		'Multiply':     'Mul'
		'Divide':       'Div'
		'Mod':          'Mod'
		'Add':          'Add'
		'Subtract':     'Sub'
		'Less':         'Lss'
		'LessEqual':    'Leq'
		'Greater':      'Gtr'
		'GreaterEqual': 'Geq'
		'Equal':        'Eql'
		'NotEqual':     'Neq'
		'And':          'And'
		'Or':           'Or'
	}
}

fn operators() map[string]int {
	return {
		'Lss': op_lt
		'Gtr': op_gt
		'Leq': op_le
		'Geq': op_ge
		'Eql': op_eq
		'Neq': op_ne
		'And': op_and
		'Or':  op_or
		'Sub': op_sub
		'Add': op_add
		'Div': op_div
		'Mul': op_mul
		'Mod': op_mod
	}
}

fn fail(msg string) {
	println(msg)
	exit(1)
}

fn (mut g Gen) emit_word(x int) {
	for i in 0 .. 4 {
		g.code << ((x >> (8 * i)) & 0xff)
	}
}

fn (mut g Gen) emit_word_at(at int, n int) {
	for i in 0 .. 4 {
		g.code[at + i] = (n >> (8 * i)) & 0xff
	}
}

fn (g &Gen) bytes_to_int(at int) int {
	mut v := u32(0)
	for i in 0 .. 4 {
		v |= u32(g.code[at + i]) << u32(8 * i)
	}
	return int(i32(v))
}

fn (mut g Gen) hole() int {
	t := g.code.len
	g.emit_word(0)
	return t
}

fn (mut g Gen) fetch_var_offset(name string) int {
	n := g.globals.index(name)
	if n >= 0 {
		return n
	}
	g.globals << name
	return g.globals.len - 1
}

fn (mut g Gen) fetch_string_offset(s string) int {
	n := g.string_pool.index(s)
	if n >= 0 {
		return n
	}
	g.string_pool << s
	return g.string_pool.len - 1
}

fn (mut g Gen) code_gen(x int) {
	if x < 0 {
		return
	}
	nd := g.nodes[x]
	match nd.kind {
		'Ident' {
			g.code << op_fetch
			n := g.fetch_var_offset(nd.value)
			g.emit_word(n)
		}
		'Integer' {
			g.code << op_push
			g.emit_word(nd.value.int())
		}
		'String' {
			g.code << op_push
			n := g.fetch_string_offset(nd.value)
			g.emit_word(n)
		}
		'Assign' {
			n := g.fetch_var_offset(g.nodes[nd.left].value)
			g.code_gen(nd.right)
			g.code << op_store
			g.emit_word(n)
		}
		'If' {
			g.code_gen(nd.left) // expr
			g.code << op_jz // if false, jump
			p1 := g.hole() // make room for jump dest
			body := g.nodes[nd.right]
			g.code_gen(body.left) // if true statements
			mut p2 := 0
			if body.right >= 0 {
				g.code << op_jmp // jump over else statements
				p2 = g.hole()
			}
			g.emit_word_at(p1, g.code.len - p1)
			if body.right >= 0 {
				g.code_gen(body.right) // else statements
				g.emit_word_at(p2, g.code.len - p2)
			}
		}
		'While' {
			p1 := g.code.len
			g.code_gen(nd.left)
			g.code << op_jz
			p2 := g.hole()
			g.code_gen(nd.right)
			g.code << op_jmp // jump back to the top
			g.emit_word(p1 - g.code.len)
			g.emit_word_at(p2, g.code.len - p2)
		}
		'Sequence' {
			g.code_gen(nd.left)
			g.code_gen(nd.right)
		}
		'Prtc' {
			g.code_gen(nd.left)
			g.code << op_prtc
		}
		'Prti' {
			g.code_gen(nd.left)
			g.code << op_prti
		}
		'Prts' {
			g.code_gen(nd.left)
			g.code << op_prts
		}
		'Negate', 'Not' {
			g.code_gen(nd.left)
			g.code << if nd.kind == 'Negate' { op_neg } else { op_not }
		}
		else {
			ops := operators()
			if nd.kind in ops {
				g.code_gen(nd.left)
				g.code_gen(nd.right)
				g.code << ops[nd.kind]
			} else {
				fail('error in code generator - found ${nd.kind}, expecting operator')
			}
		}
	}
}

fn (g &Gen) list_code() {
	mut out := 'Datasize: ${g.globals.len} Strings: ${g.string_pool.len}\n'
	for s in g.string_pool {
		out += s + '\n'
	}
	mut pc := 0
	for pc < g.code.len {
		out += '${pc:4} '
		op := g.code[pc]
		pc++
		if op == op_fetch || op == op_store {
			out += '${op_names[op]} [${g.bytes_to_int(pc)}]\n'
			pc += 4
		} else if op == op_push {
			out += 'push  ${g.bytes_to_int(pc)}\n'
			pc += 4
		} else if op == op_jmp {
			out += 'jmp    (${g.bytes_to_int(pc)}) ${pc + g.bytes_to_int(pc)}\n'
			pc += 4
		} else if op == op_jz {
			out += 'jz     (${g.bytes_to_int(pc)}) ${pc + g.bytes_to_int(pc)}\n'
			pc += 4
		} else if op >= op_add && op <= op_halt {
			out += op_names[op] + '\n'
		} else {
			fail('list_code: Unknown opcode ${op}')
		}
	}
	print(out)
}

fn (mut g Gen) load_ast() int {
	mut line := ''
	if g.pos < g.lines.len {
		line = g.lines[g.pos].trim_right(' \t\r')
		g.pos++
	}
	sp := line.index(' ') or { -1 }
	text := if sp < 0 { line } else { line[..sp] }
	if text == ';' {
		return -1
	}
	syms := all_syms()
	if text !in syms {
		fail('Unknown token ${text}')
	}
	kind := syms[text]
	if sp >= 0 {
		g.nodes << Node{
			kind:  kind
			left:  -1
			right: -1
			value: line[sp..].trim_left(' ')
		}
		return g.nodes.len - 1
	}
	left := g.load_ast()
	right := g.load_ast()
	g.nodes << Node{
		kind:  kind
		left:  left
		right: right
	}
	return g.nodes.len - 1
}

fn main() {
	file_name := if os.args.len > 1 { os.args[1] } else { 'rsc/input.txt' }
	lines := os.read_lines(file_name) or {
		fail("Can't open ${file_name}")
		return
	}
	mut g := Gen{
		lines: lines
	}
	root := g.load_ast()
	g.code_gen(root)
	g.code << op_halt
	g.list_code()
}
