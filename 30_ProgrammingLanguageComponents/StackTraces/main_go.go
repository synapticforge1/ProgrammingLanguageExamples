// Rosetta Code: Stack traces - https://rosettacode.org/wiki/Stack_traces
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to print the current goroutine only (all=false, so no other goroutine's number or state), with each file path reduced to its base name and the "+0x" offsets and the "goroutine N [running]:" line dropped. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"regexp"
	"runtime"
	"strings"
)

func inner() {
	stackTrace := make([]byte, 1024)
	n := runtime.Stack(stackTrace, false)
	stackTrace = stackTrace[:n]
	text := string(stackTrace)
	text = text[strings.Index(text, "\n")+1:]                          // drop "goroutine N [running]:"
	text = regexp.MustCompile(`\t.*[/\\]`).ReplaceAllString(text, "\t") // keep the base file name
	text = regexp.MustCompile(` \+0x[0-9a-f]+`).ReplaceAllString(text, "")
	fmt.Printf("%s\n", text)
}

func middle() { inner() }

func outer() { middle() }

func main() {
	outer()
}
