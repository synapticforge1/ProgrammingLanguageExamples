// Rosetta Code: Subleq - https://rosettacode.org/wiki/Subleq
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data (rsc/subleqCode.txt). See ATTRIBUTION.md.
import os

// Subleq interpreter, in V.
// Memory is an array of signed integers. Each step reads A, B, C
// at the instruction pointer and advances it by 3:
//  - A == -1: read a character of input into mem[B] (-1 at EOF)
//  - B == -1: output the character stored at mem[A]
//  - else: mem[B] -= mem[A]; if the result is <= 0, jump to C
// Execution halts when the instruction pointer goes negative.
// Runs the task's "Hello, world!" machine code (no input needed).

fn run_subleq(program []int, input string) string {
	mut mem := program.clone()
	mut out := []u8{}
	mut in_pos := 0
	mut ip := 0
	for ip >= 0 {
		a := mem[ip]
		b := mem[ip + 1]
		c := mem[ip + 2]
		ip += 3
		if a == -1 {
			if in_pos < input.len {
				mem[b] = int(input[in_pos])
				in_pos++
			} else {
				mem[b] = -1
			}
		} else if b == -1 {
			out << u8(mem[a])
		} else {
			mem[b] -= mem[a]
			if mem[b] <= 0 {
				ip = c
			}
		}
	}
	return out.bytestr()
}

fn main() {
	// rsc/subleqCode.txt: the number of words, then the words
	text := os.read_file('rsc/subleqCode.txt') or { panic(err) }
	program := text.fields()[1..].map(it.int())
	out := run_subleq(program, '')
	print(out)
}
