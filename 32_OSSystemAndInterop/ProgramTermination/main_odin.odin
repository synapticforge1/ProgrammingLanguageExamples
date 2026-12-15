// Rosetta Code: Program termination - https://rosettacode.org/wiki/Program_termination
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Cleanup is a libc atexit handler; libc.exit(0) runs it, so the line after exit never prints.
package main

import "core:c/libc"
import "core:fmt"

cleanup :: proc "c" () {
	libc.puts("Cleanup: exit handler ran")
}

main :: proc() {
	problem := true
	libc.atexit(cleanup)
	fmt.println("The program is running")
	if problem {
		fmt.println("A problem occurred: exiting early with status 0")
		libc.exit(0)
	}
	fmt.println("This line won't be printed")
}
