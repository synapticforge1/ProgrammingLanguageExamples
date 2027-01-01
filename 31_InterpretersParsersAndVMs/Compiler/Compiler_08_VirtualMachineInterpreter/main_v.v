// Rosetta Code: Compiler/virtual machine interpreter - https://rosettacode.org/wiki/Compiler/virtual_machine_interpreter
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D99): a backslash before any character but n or another backslash is kept (the program hung on it).
import os

const fetch_ = 0
const store_ = 1
const push_ = 2
const add_ = 3
const sub_ = 4
const mul_ = 5
const div_ = 6
const mod_ = 7
const lt_ = 8
const gt_ = 9
const le_ = 10
const ge_ = 11
const eq_ = 12
const ne_ = 13
const and_ = 14
const or_ = 15
const neg_ = 16
const not_ = 17
const jmp_ = 18
const jz_ = 19
const prtc_ = 20
const prts_ = 21
const prti_ = 22
const halt_ = 23

const word_size = 4

struct Vm {
mut:
	code        []u8
	string_pool []string
	out         []u8
}

fn fail(msg string) {
	println(msg)
	exit(1)
}

fn code_of(instr string) int {
	names := ['fetch', 'store', 'push', 'add', 'sub', 'mul', 'div', 'mod', 'lt', 'gt', 'le', 'ge', 'eq',
		'ne', 'and', 'or', 'neg', 'not', 'jmp', 'jz', 'prtc', 'prts', 'prti', 'halt']
	for i, nm in names {
		if nm == instr {
			return i
		}
	}
	return -1
}

fn (mut vm Vm) emit_word(x int) {
	for i in 0 .. 4 {
		vm.code << u8((x >> (8 * i)) & 0xff)
	}
}

fn (vm &Vm) bytes_to_int(pc int) int {
	v := u32(vm.code[pc]) | (u32(vm.code[pc + 1]) << 8) | (u32(vm.code[pc + 2]) << 16) | (u32(vm.code[pc + 3]) << 24)
	// Note (V 0.5.3 and later): int is 64 bits wide, so i32 comes first: jump offsets can be negative.
	return int(i32(v))
}

fn b2i(b bool) int {
	return if b { 1 } else { 0 }
}

fn (mut vm Vm) run_vm(data_size int) {
	mut stack := []int{len: data_size + 1}
	mut pc := 0
	for {
		op := int(vm.code[pc])
		pc++
		n := stack.len
		match op {
			fetch_ {
				stack << stack[vm.bytes_to_int(pc)]
				pc += word_size
			}
			store_ {
				v := stack.pop()
				stack[vm.bytes_to_int(pc)] = v
				pc += word_size
			}
			push_ {
				stack << vm.bytes_to_int(pc)
				pc += word_size
			}
			add_ { stack[n - 2] = stack[n - 2] + stack[n - 1]; stack.pop() }
			sub_ { stack[n - 2] = stack[n - 2] - stack[n - 1]; stack.pop() }
			mul_ { stack[n - 2] = stack[n - 2] * stack[n - 1]; stack.pop() }
			// use C like division semantics
			div_ { stack[n - 2] = stack[n - 2] / stack[n - 1]; stack.pop() }
			mod_ { stack[n - 2] = stack[n - 2] % stack[n - 1]; stack.pop() }
			lt_ { stack[n - 2] = b2i(stack[n - 2] < stack[n - 1]); stack.pop() }
			gt_ { stack[n - 2] = b2i(stack[n - 2] > stack[n - 1]); stack.pop() }
			le_ { stack[n - 2] = b2i(stack[n - 2] <= stack[n - 1]); stack.pop() }
			ge_ { stack[n - 2] = b2i(stack[n - 2] >= stack[n - 1]); stack.pop() }
			eq_ { stack[n - 2] = b2i(stack[n - 2] == stack[n - 1]); stack.pop() }
			ne_ { stack[n - 2] = b2i(stack[n - 2] != stack[n - 1]); stack.pop() }
			and_ { stack[n - 2] = b2i(stack[n - 2] != 0 && stack[n - 1] != 0); stack.pop() }
			or_ { stack[n - 2] = b2i(stack[n - 2] != 0 || stack[n - 1] != 0); stack.pop() }
			neg_ { stack[n - 1] = -stack[n - 1] }
			not_ { stack[n - 1] = b2i(stack[n - 1] == 0) }
			jmp_ { pc += vm.bytes_to_int(pc) }
			jz_ {
				if stack.pop() != 0 {
					pc += word_size
				} else {
					pc += vm.bytes_to_int(pc)
				}
			}
			prtc_ { vm.out << u8(stack.pop()) }
			prts_ { vm.out << vm.string_pool[stack.pop()].bytes() }
			prti_ { vm.out << stack.pop().str().bytes() }
			halt_ { return }
			else {}
		}
	}
}

fn str_trans(srce string) string {
	mut dest := []u8{}
	mut i := 0
	for i < srce.len {
		if srce[i] == `\\` && i + 1 < srce.len {
			if srce[i + 1] == `n` {
				dest << u8(`\n`)
				i += 2
			} else if srce[i + 1] == `\\` {
				dest << u8(`\\`)
				i += 2
			} else {
				dest << srce[i]
				i++
			}
		} else {
			dest << srce[i]
			i++
		}
	}
	return dest.bytestr()
}

fn (mut vm Vm) load_code(text string) int {
	lines := text.split('\n')
	mut ln := 0
	first := lines[ln]
	ln++
	if first.len == 0 {
		fail('empty line')
	}
	line_list := first.fields()
	data_size := line_list[1].int()
	n_strings := line_list[3].int()

	for _ in 0 .. n_strings {
		vm.string_pool << str_trans(lines[ln].trim_space().trim('"'))
		ln++
	}

	for ln < lines.len {
		parts := lines[ln].fields()
		ln++
		if parts.len == 0 {
			continue
		}
		offset := parts[0].int()
		instr := parts[1]
		opcode := code_of(instr)
		if opcode < 0 {
			fail('Unknown instruction ${instr} at ${offset}')
		}
		vm.code << u8(opcode)
		if opcode == jmp_ || opcode == jz_ {
			p := parts[3].int()
			vm.emit_word(p - (offset + 1))
		} else if opcode == push_ {
			vm.emit_word(parts[2].int())
		} else if opcode == fetch_ || opcode == store_ {
			vm.emit_word(parts[2].trim('[]').int())
		}
	}
	return data_size
}

fn main() {
	name := if os.args.len > 1 { os.args[1] } else { 'rsc/input.txt' }
	text := os.read_file(name) or {
		fail("Can't open ${name}")
		return
	}
	mut vm := Vm{}
	data_size := vm.load_code(text)
	vm.run_vm(data_size)
	print(vm.out.bytestr())
}
