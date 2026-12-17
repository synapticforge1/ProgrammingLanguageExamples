// Rosetta Code: Stack traces - https://rosettacode.org/wiki/Stack_traces
// Transliterated from main_cs.cs (Rosetta Code has no Odin solution). Odin's core:debug/trace resolves frames only in a -debug build, and verify builds with -o:speed, so by D73 each procedure pushes its #procedure name and base file name:line (#location) on a stack that inner prints. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:path/filepath"

stack: [dynamic]string

push :: proc(name: string, loc: string) {
	append(&stack, fmt.aprintf("at %s() in %s", name, loc))
}

site :: proc(loc := #caller_location) -> string {
	return fmt.tprintf("%s:line %d", filepath.base(loc.file_path), loc.line)
}

inner :: proc() {
	push(#procedure, site())
	#reverse for frame in stack {
		fmt.println(frame)
	}
	pop(&stack)
}

middle :: proc() {
	push(#procedure, site())
	inner()
	pop(&stack)
}

outer :: proc() {
	push(#procedure, site())
	middle()
	pop(&stack)
}

main :: proc() {
	push(#procedure, site())
	outer()
	pop(&stack)
}
