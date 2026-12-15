// Rosetta Code: Use another language to call a function - https://rosettacode.org/wiki/Use_another_language_to_call_a_function
// Adapted from the Rosetta Code Go solution (GFDL 1.3), updated to run as the Query process without cgo. See ATTRIBUTION.md.
// D37: host.c (the task's C main) calls Query by starting this program: it reads the buffer capacity as a decimal line on stdin and prints the string and a newline if it fits, nothing if not.
package main

import "fmt"

const msg = "Here am I"

// Query copies msg into buf and returns its length, or 0 when it does not fit.
func Query(buf []byte, length int) int {
	if length < len(msg) {
		return 0
	}
	return copy(buf, msg)
}

func main() {
	var size int
	if _, err := fmt.Scan(&size); err != nil {
		return
	}
	buf := make([]byte, 1024)
	if n := Query(buf, size); n > 0 {
		fmt.Println(string(buf[:n]))
	}
}
