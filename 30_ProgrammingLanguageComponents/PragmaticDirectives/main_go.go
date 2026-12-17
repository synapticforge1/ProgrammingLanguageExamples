// Rosetta Code: Pragmatic directives - https://rosettacode.org/wiki/Pragmatic_directives
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to a running program. See ATTRIBUTION.md.
//go:build !ignore

// The build constraint above is the Rosetta Code example: a file is compiled only when its expression is true
// ("go build -tags ignore" would leave this file out).
package main

import "fmt"

//go:noinline
func add(a, b int) int { return a + b }

//go:nosplit
func sub(a, b int) int { return a - b }

//go:generate echo run only by "go generate", never by "go run"

func main() {
	fmt.Println("//go:build !ignore: this file is part of the build")
	fmt.Println("//go:noinline add(2, 3) =", add(2, 3))
	fmt.Println("//go:nosplit sub(5, 3) =", sub(5, 3))
}
