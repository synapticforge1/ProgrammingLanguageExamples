package main

import (
	"fmt"
)

func main() {
	x := 42
	if x != 42 {
		panic("Assertion failed: x != 42")
	}
	if x != 5 {
		panic(fmt.Sprintf("Assertion failed: x (%d) != 5", x))
	}
}
