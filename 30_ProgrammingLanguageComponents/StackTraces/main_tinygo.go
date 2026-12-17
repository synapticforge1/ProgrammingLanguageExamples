// Rosetta Code: Stack traces - https://rosettacode.org/wiki/Stack_traces
// Transliterated from main_go.go (Rosetta Code has no TinyGo solution). TinyGo has no stack-trace support (runtime.Stack and runtime.Callers return nothing), so by D73 each function pushes its own name on a stack that inner prints, innermost first. See ATTRIBUTION.md.
package main

import "fmt"

var stack []string

func enter(name string) func() {
	stack = append(stack, name)
	return func() { stack = stack[:len(stack)-1] }
}

func inner() {
	defer enter("main.inner()")()
	for i := len(stack) - 1; i >= 0; i-- {
		fmt.Println(stack[i])
	}
}

func middle() {
	defer enter("main.middle()")()
	inner()
}

func outer() {
	defer enter("main.outer()")()
	middle()
}

func main() {
	defer enter("main.main()")()
	outer()
}
