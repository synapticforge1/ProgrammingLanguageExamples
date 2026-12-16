// Rosetta Code: Parsing/RPN calculator algorithm - https://rosettacode.org/wiki/Parsing/RPN_calculator_algorithm
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The stack holds f64 instead of f32 and prints as main_py does: a list of floats in Python's repr.
import math

const (
    supported_operations = ['+', '-', '*', '/', '^']
    max_depth = 256
)

struct Stack {
mut:
	data  []f64 = [f64(0)].repeat(max_depth)
	depth int
}

fn (mut stack Stack) push(value f64) {
	if stack.depth >= max_depth {
		println('Stack Overflow!!')
		return
	}
	stack.data[stack.depth] = value
	stack.depth++
}

fn (mut stack Stack) pop() !f64 {
	if stack.depth > 0 {
		stack.depth--
		result := stack.data[stack.depth]
		return result
	}
	return error('Stack Underflow!!')
}

fn (stack Stack) peek() !f64 {
	if stack.depth > 0 {
		result := stack.data[0]
		return result
	}
	return error('Out of Bounds...')
}

fn (mut stack Stack) rpn(input string) !f64 {
	tokens := input.split(' ')
	mut a := f64(0)
	mut b := f64(0)
	for token in tokens {
		if token.str.is_digit() {
			stack.push(token.f64())
		} else if token in supported_operations {
			b = stack.pop() or { f64(0) }
			a = stack.pop() or { f64(0) }
			match token {
				'+' {
					stack.push(a + b)
				}
				'-' {
					stack.push(a - b)
				}
				'*' {
					stack.push(a * b)
				}
				'/' {
					stack.push(a / b)
				}
				'^' {
					stack.push(math.pow(a, b))
				}
				else {
					println('Oofffff')
				}
			}
		}
		print('${token} [')
		for i := 0; i < stack.depth; i++ {
			print(stack.data[i].str())
			if i < stack.depth - 1 {
				print(', ')
			}
		}
		println(']')
	}
	return stack.peek()
}

fn main() {
	mut calc := Stack{}
	calc.rpn('3 4 2 * 1 5 - 2 3 ^ ^ / +') or { return }
}
