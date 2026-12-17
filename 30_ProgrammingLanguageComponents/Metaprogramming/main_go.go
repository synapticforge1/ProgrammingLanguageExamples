// Rosetta Code: Metaprogramming - https://rosettacode.org/wiki/Metaprogramming
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to print a generic function as well. See ATTRIBUTION.md.
// Go has no macros; the RC entry is its predeclared-identifier shadowing. Generics are added as the language's
// closest compile-time code generation (the compiler instantiates Map once per type).
package main

import "fmt"

type person struct {
	name string
	age  int
}

func copy(p person) person {
	return person{p.name, p.age}
}

// Map is instantiated by the compiler for each pair of types it is used with.
func Map[T, U any](xs []T, f func(T) U) []U {
	out := make([]U, 0, len(xs))
	for _, x := range xs {
		out = append(out, f(x))
	}
	return out
}

func main() {
	p := person{"Dave", 40}
	fmt.Println(p)
	q := copy(p)
	fmt.Println(q)
	/*
	   is := []int{1, 2, 3}
	   it := make([]int, 3)
	   copy(it, is)
	*/
	fmt.Println(Map([]int{1, 2, 3}, func(i int) string { return fmt.Sprint(i * i) }))
	fmt.Println(Map([]string{"a", "bc"}, func(s string) int { return len(s) }))
}
