// Rosetta Code: Scope modifiers - https://rosettacode.org/wiki/Scope_modifiers
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Odin procedures cannot capture a caller's locals, so the outer x is passed in; the package-level x is reached as a plain name. Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

x := "From global scope"

scoped_local :: proc() {
	x := "scope local" // shadows the package-level x
	fmt.printfln("scoped_local scope gives x = %s", x)
}

scoped_nonlocal :: proc(outer_x: string) {
	fmt.printfln("scoped_nonlocal scope gives x = %s", outer_x)
}

scoped_global :: proc() {
	fmt.printfln("scoped_global scope gives x = %s", x)
}

scoped_notdefinedlocally :: proc(outer_x: string) {
	fmt.printfln("scoped_notdefinedlocally scope gives x = %s", outer_x)
}

outerfunc :: proc() {
	x := "From scope at outerfunc"
	scoped_local()
	scoped_nonlocal(x)
	scoped_global()
	scoped_notdefinedlocally(x)
}

main :: proc() {
	outerfunc()
}
