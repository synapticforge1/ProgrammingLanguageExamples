// Rosetta Code: Stack - https://rosettacode.org/wiki/Stack
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
const max_depth = 256

struct Stack {
mut:
	data  []int = []int{len: max_depth}
	depth int
}

fn (mut s Stack) push(v int) {
	if s.depth >= max_depth {
		return
	}
	println('push ${v}')
	s.data[s.depth] = v
	s.depth++
}

fn (mut s Stack) pop() !int {
	if s.depth > 0 {
		s.depth--
		result := s.data[s.depth]
		println('pop ${result}')
		return result
	}
	return error('Stack Underflow!!')
}

fn (s Stack) peek() !int {
	if s.depth > 0 {
		return s.data[s.depth - 1]
	}
	return error('Out of Bounds...')
}

fn (s Stack) empty() bool {
	return s.depth == 0
}

fn main() {
	mut stack := Stack{}
	println('empty: ${stack.empty()}')
	for i in 1 .. 4 {
		stack.push(i)
	}
	println('empty: ${stack.empty()}')
	for !stack.empty() {
		stack.pop() or { return }
	}
	println('empty: ${stack.empty()}')
}
