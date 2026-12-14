// Rosetta Code: Associative array/Iteration - https://rosettacode.org/wiki/Associative_array/Iteration
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data (a key slice fixes the order, because Go randomizes map iteration). See ATTRIBUTION.md.
package main

import "fmt"

func main() {
	myMap := map[string]int{
		"hello": 13,
		"world": 31,
		"!":     71}
	order := []string{"hello", "world", "!"}

	// iterating over key-value pairs:
	for _, key := range order {
		fmt.Printf("key = %s, value = %d\n", key, myMap[key])
	}

	// iterating over keys:
	for _, key := range order {
		fmt.Printf("key = %s\n", key)
	}
	for _, key := range order {
		fmt.Printf("key = %s\n", key)
	}

	// iterating over values:
	for _, key := range order {
		fmt.Printf("value = %d\n", myMap[key])
	}
}
