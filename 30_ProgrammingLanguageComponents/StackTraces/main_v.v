// Rosetta Code: Stack traces - https://rosettacode.org/wiki/Stack_traces
// Transliterated from main_c.c (Rosetta Code has no V solution). V's print_backtrace() writes to stderr with addresses, so by D73 each function pushes its @FN and @LINE on a stack (passed down, since verify builds without -enable-globals) that inner prints to stdout. See ATTRIBUTION.md.
import os

fn push(mut stack []string, name string, line string) {
	stack << 'at ${name}() in ${os.file_name(@FILE)}:line ${line}'
}

fn inner(mut stack []string) {
	push(mut stack, @FN, @LINE)
	for i := stack.len - 1; i >= 0; i-- {
		println(stack[i])
	}
	stack.pop()
}

fn middle(mut stack []string) {
	push(mut stack, @FN, @LINE)
	inner(mut stack)
	stack.pop()
}

fn outer(mut stack []string) {
	push(mut stack, @FN, @LINE)
	middle(mut stack)
	stack.pop()
}

fn main() {
	mut stack := []string{}
	push(mut stack, @FN, @LINE)
	outer(mut stack)
	stack.pop()
}
