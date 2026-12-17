// Rosetta Code: Partial function application - https://rosettacode.org/wiki/Partial_function_application
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"strconv"
	"strings"
)

// Using a method bound to a function type:

// fn is a simple function taking an integer and returning another.
type fn func(int) int

// fs applies fn to each argument returning all results.
func (f fn) fs(s ...int) (r []int) {
	for _, i := range s {
		r = append(r, f(i))
	}
	return r
}

// Two simple functions for demonstration.
func f1(i int) int { return i * 2 }
func f2(i int) int { return i * i }

func show(s []int) string {
	parts := make([]string, len(s))
	for i, n := range s {
		parts[i] = strconv.Itoa(n)
	}
	return "[" + strings.Join(parts, ", ") + "]"
}

func main() {
	// Turning a method into a function bound to it's reciever:
	fsf1 := fn(f1).fs
	fsf2 := fn(f2).fs

	fmt.Println(show(fsf1(1, 2, 3, 4)))
	fmt.Println(show(fsf2(1, 2, 3, 4)))
}
