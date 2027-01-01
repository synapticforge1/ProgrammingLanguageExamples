// Rosetta Code: Compiler/virtual machine interpreter - https://rosettacode.org/wiki/Compiler/virtual_machine_interpreter
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D99): a backslash before any character but n or another backslash is kept (the program hung on it).
package main

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"

FETCH :: 0
STORE :: 1
PUSH :: 2
ADD :: 3
SUB :: 4
MUL :: 5
DIV :: 6
MOD :: 7
LT :: 8
GT :: 9
LE :: 10
GE :: 11
EQ :: 12
NE :: 13
AND :: 14
OR :: 15
NEG :: 16
NOT :: 17
JMP :: 18
JZ :: 19
PRTC :: 20
PRTS :: 21
PRTI :: 22
HALT :: 23

WORD_SIZE :: 4

names := [24]string{
	"fetch", "store", "push", "add", "sub", "mul", "div", "mod", "lt", "gt", "le", "ge",
	"eq", "ne", "and", "or", "neg", "not", "jmp", "jz", "prtc", "prts", "prti", "halt",
}

code: [dynamic]u8
string_pool: [dynamic]string
out: strings.Builder

fail :: proc(msg: string) {
	fmt.println(msg)
	os.exit(1)
}

emit_word :: proc(x: i32) {
	u := u32(x)
	for i in 0 ..< 4 {
		append(&code, u8((u >> uint(8 * i)) & 0xff))
	}
}

bytes_to_int :: proc(pc: int) -> i32 {
	v := u32(code[pc]) | (u32(code[pc + 1]) << 8) | (u32(code[pc + 2]) << 16) | (u32(code[pc + 3]) << 24)
	return i32(v)
}

b2i :: proc(b: bool) -> i32 {
	return 1 if b else 0
}

run_vm :: proc(data_size: int) {
	stack: [dynamic]i32
	for _ in 0 ..< data_size + 1 {
		append(&stack, 0)
	}
	pc := 0
	for {
		op := int(code[pc])
		pc += 1
		n := len(stack)
		switch op {
		case FETCH:
			append(&stack, stack[bytes_to_int(pc)])
			pc += WORD_SIZE
		case STORE:
			v := pop(&stack)
			stack[bytes_to_int(pc)] = v
			pc += WORD_SIZE
		case PUSH:
			append(&stack, bytes_to_int(pc))
			pc += WORD_SIZE
		case ADD: stack[n - 2] = stack[n - 2] + stack[n - 1]; pop(&stack)
		case SUB: stack[n - 2] = stack[n - 2] - stack[n - 1]; pop(&stack)
		case MUL: stack[n - 2] = stack[n - 2] * stack[n - 1]; pop(&stack)
		// use C like division semantics
		case DIV: stack[n - 2] = stack[n - 2] / stack[n - 1]; pop(&stack)
		case MOD: stack[n - 2] = stack[n - 2] % stack[n - 1]; pop(&stack)
		case LT: stack[n - 2] = b2i(stack[n - 2] < stack[n - 1]); pop(&stack)
		case GT: stack[n - 2] = b2i(stack[n - 2] > stack[n - 1]); pop(&stack)
		case LE: stack[n - 2] = b2i(stack[n - 2] <= stack[n - 1]); pop(&stack)
		case GE: stack[n - 2] = b2i(stack[n - 2] >= stack[n - 1]); pop(&stack)
		case EQ: stack[n - 2] = b2i(stack[n - 2] == stack[n - 1]); pop(&stack)
		case NE: stack[n - 2] = b2i(stack[n - 2] != stack[n - 1]); pop(&stack)
		case AND: stack[n - 2] = b2i(stack[n - 2] != 0 && stack[n - 1] != 0); pop(&stack)
		case OR: stack[n - 2] = b2i(stack[n - 2] != 0 || stack[n - 1] != 0); pop(&stack)
		case NEG: stack[n - 1] = -stack[n - 1]
		case NOT: stack[n - 1] = b2i(stack[n - 1] == 0)
		case JMP: pc += int(bytes_to_int(pc))
		case JZ:
			if pop(&stack) != 0 {
				pc += WORD_SIZE
			} else {
				pc += int(bytes_to_int(pc))
			}
		case PRTC: strings.write_byte(&out, u8(pop(&stack)))
		case PRTS: strings.write_string(&out, string_pool[pop(&stack)])
		case PRTI: strings.write_int(&out, int(pop(&stack)))
		case HALT: return
		}
	}
}

str_trans :: proc(srce: string) -> string {
	dest: strings.Builder
	i := 0
	for i < len(srce) {
		if srce[i] == '\\' && i + 1 < len(srce) {
			if srce[i + 1] == 'n' {
				strings.write_byte(&dest, '\n')
				i += 2
			} else if srce[i + 1] == '\\' {
				strings.write_byte(&dest, '\\')
				i += 2
			} else {
				strings.write_byte(&dest, srce[i])
				i += 1
			}
		} else {
			strings.write_byte(&dest, srce[i])
			i += 1
		}
	}
	return strings.to_string(dest)
}

load_code :: proc(text: string) -> int {
	t := text
	lines: [dynamic]string
	for line in strings.split_lines_iterator(&t) {
		append(&lines, line)
	}
	ln := 0
	if len(lines) == 0 || len(lines[0]) == 0 {
		fail("empty line")
	}
	line_list := strings.fields(lines[ln])
	ln += 1
	data_size, _ := strconv.parse_int(line_list[1])
	n_strings, _ := strconv.parse_int(line_list[3])

	for _ in 0 ..< n_strings {
		append(&string_pool, str_trans(strings.trim(lines[ln], "\"\r")))
		ln += 1
	}

	for ; ln < len(lines); ln += 1 {
		parts := strings.fields(lines[ln])
		if len(parts) == 0 {
			continue
		}
		offset, _ := strconv.parse_int(parts[0])
		instr := parts[1]
		opcode := -1
		for k in 0 ..< 24 {
			if names[k] == instr {
				opcode = k
				break
			}
		}
		if opcode < 0 {
			fail(fmt.tprintf("Unknown instruction %s at %d", instr, offset))
		}
		append(&code, u8(opcode))
		if opcode == JMP || opcode == JZ {
			p, _ := strconv.parse_int(parts[3])
			emit_word(i32(p - (offset + 1)))
		} else if opcode == PUSH {
			v, _ := strconv.parse_int(parts[2])
			emit_word(i32(v))
		} else if opcode == FETCH || opcode == STORE {
			v, _ := strconv.parse_int(strings.trim(parts[2], "[]"))
			emit_word(i32(v))
		}
	}
	return data_size
}

main :: proc() {
	name := os.args[1] if len(os.args) > 1 else "rsc/input.txt"
	data, err := os.read_entire_file_from_path(name, context.allocator)
	if err != nil {
		fail(fmt.tprintf("Can't open %s", name))
	}
	data_size := load_code(string(data))
	run_vm(data_size)
	fmt.print(strings.to_string(out))
}
