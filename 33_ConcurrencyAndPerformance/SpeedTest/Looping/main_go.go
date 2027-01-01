// Original benchmark from this collection (not a Rosetta Code task): Looping
// Transliterated from main_py.py.
package main

import (
	"fmt"
	"os"
	"strconv"
	"strings"
	"time"
)

func runner() string {
	// A pre-sized byte buffer filled with strconv.AppendInt avoids fmt and repeated concatenation.
	buf := make([]byte, 0, 8000000)
	for i := 1; i <= 1000000; i++ {
		buf = strconv.AppendInt(buf, int64(i), 10)
		buf = append(buf, ' ')
	}
	return string(buf)
}

func main() {
	start := time.Now()
	output := runner()
	elapsed := time.Since(start)

	// The string itself is not printed (about 6.9 MB); a summary read back from it is.
	fmt.Printf("Built a string of %d numbers: %d characters\n", strings.Count(output, " "), len(output))
	fields := strings.Fields(output)
	fmt.Printf("Last number: %s\n", fields[len(fields)-1])

	fmt.Fprintf(os.Stderr, "%f milli-s\n", float64(elapsed.Nanoseconds())/1e6)
}
