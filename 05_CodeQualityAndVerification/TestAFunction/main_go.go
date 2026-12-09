// Rosetta Code: Test a function - https://rosettacode.org/wiki/Test_a_function
// Adapted from the Rosetta Code Go solution (GFDL 1.3), updated to run as one program with plain asserts instead of the testing package and go test (D14). See ATTRIBUTION.md. The test data is main_py.py's.
package main

import (
	"fmt"
	"os"
	"strings"
)

// IsPal reports whether s reads the same backwards (by runes).
func IsPal(s string) bool {
	r := []rune(s)
	for i, j := 0, len(r)-1; i < j; i, j = i+1, j-1 {
		if r[i] != r[j] {
			return false
		}
	}
	return true
}

var failed bool

func Error(args ...any) {
	fmt.Fprintln(os.Stderr, args...)
	failed = true
}

func TestPals() {
	pals := []string{"", "a", "aa", "baab", "ba_ab", "ba _ ab"}
	for _, s := range pals {
		if !IsPal(s) {
			Error("IsPal returned false on palindrome,", s)
		}
	}
}

func TestNonPals() {
	nps := []string{"baa", "ba_ ab", "abab"}
	for _, s := range nps {
		if IsPal(s) {
			Error("IsPal returned true on non-palindrome,", s)
		}
	}
}

func TestLong() {
	x := strings.Repeat("ab", 1<<15)
	if len(x) != 65536 {
		Error("length of x is", len(x), "expected 65536")
	}
	r := []rune(x)
	for i, j := 0, len(r)-1; i < j; i, j = i+1, j-1 {
		r[i], r[j] = r[j], r[i]
	}
	long := x + string(r)
	if !IsPal(long) {
		Error("IsPal returned false on the long palindrome")
	}
	if len(long) != 131072 {
		Error("length of the long palindrome is", len(long), "expected 131072")
	}
}

func main() {
	TestPals()
	TestNonPals()
	TestLong()
	if failed {
		os.Exit(1)
	}
	fmt.Println("All tests passed!")
}
