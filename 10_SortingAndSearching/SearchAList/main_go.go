// Rosetta Code: Search a list - https://rosettacode.org/wiki/Search_a_list
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "fmt"

var haystack = []string{"Zig", "Zag", "Wally", "Ronald", "Bush", "Krusty", "Charlie", "Bush", "Bozo"}

func main() {
	printSearchForward("Washington")
	printSearchForward("Bush")
}

// The search uses panic as an exception-like mechanism, as the task requests.
// Note however, this is not idiomatic in Go and in fact is considered bad practice.
func printSearchForward(s string) {
	defer func() {
		if x := recover(); x != nil {
			if err, ok := x.(string); ok && err == "no match" {
				fmt.Printf("%s is not in haystack\n", s)
				return
			}
			panic(x)
		}
	}()
	fmt.Println(searchForwardPanic(s), s)
}

func searchForwardPanic(s string) int {
	for i, h := range haystack {
		if h == s {
			return i
		}
	}
	panic("no match")
}
