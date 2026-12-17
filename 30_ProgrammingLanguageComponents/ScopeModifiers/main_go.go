// Rosetta Code: Scope modifiers - https://rosettacode.org/wiki/Scope_modifiers
// Transliterated from main_py.py (Rosetta Code has no Go solution). Go cannot name a package variable that a local hides, so scoped_global calls a package-level function. Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "fmt"

var x = "From global scope"

func globalX() string { return x }

func outerfunc() {
	x := "From scope at outerfunc"

	scopedLocal := func() string {
		x := "scope local"
		return "scoped_local scope gives x = " + x
	}
	fmt.Println(scopedLocal())

	scopedNonlocal := func() string { return "scoped_nonlocal scope gives x = " + x }
	fmt.Println(scopedNonlocal())

	scopedGlobal := func() string { return "scoped_global scope gives x = " + globalX() }
	fmt.Println(scopedGlobal())

	scopedNotdefinedlocally := func() string { return "scoped_notdefinedlocally scope gives x = " + x }
	fmt.Println(scopedNotdefinedlocally())
}

func main() {
	outerfunc()
}
