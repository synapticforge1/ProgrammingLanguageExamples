// Rosetta Code: Call a function - https://rosettacode.org/wiki/Call_a_function
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Adapted: the RC solution shows call forms; the shared functions are defined here. Go has no optional or named
// arguments: RC's Params struct passes named ones, and a variadic parameter takes the list (RC's h(string, ...int)).
package main

import (
	"fmt"
	"math"
	"strings"
)

type Params struct {
	i, j int
}

func fun1() { fmt.Println("No arguments") }

func fun2(i int) { fmt.Printf("One argument = %d\n", i) }

func fun3(p Params) {
	fmt.Printf("One required argument = %d, one optional argument = %d\n", p.i, p.j)
}

func fun4(v ...int) {
	s := make([]string, len(v))
	for k, x := range v {
		s[k] = fmt.Sprint(x)
	}
	fmt.Printf("Variable number of arguments = [%s]\n", strings.Join(s, ", "))
}

func fun5(i int) int { return i * i }

func fun6(i int, f func(int) int) int { return f(i) }

func fun7(i int) float64 { return float64(i) / 2.0 }

// partial application as in RC (mkAdd): the closure keeps x
func fun8(x string) func(string) string {
	return func(y string) string { return x + " " + y }
}

func main() {
	fun1()                      // no arguments
	fun2(2)                     // fixed number of arguments, one here
	fun3(Params{i: 3})          // optional argument, zero value used here
	fun4(4, 5, 6)               // variable number of arguments
	fun3(Params{j: 8, i: 7})    // named arguments, order unimportant
	b := false
	if b {
		fun1()
	} else {
		fun2(9) // statement context
	}
	fmt.Println(1 + fun6(4, fun5) + 3) // first class context within an expression
	fmt.Println(fun5(5))               // obtaining return value
	fmt.Println(math.Round(2.6))       // built-in function
	fun1()                             // subroutine (no result)
	fmt.Println(fun7(11))
	fmt.Println(fun8("Hello")("world"))
}
