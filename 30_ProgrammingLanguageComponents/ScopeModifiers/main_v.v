// Rosetta Code: Scope modifiers - https://rosettacode.org/wiki/Scope_modifiers
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), with the Python task's four x lookups added; V has no nested named functions, so closures stand in (a V closure copies what it captures), and a closure that shadows a module constant breaks V 0.5.2's C output, so the global is named global_x. See ATTRIBUTION.md.
const global_x = 'From global scope'

// To export a function from a module we have to use `pub`
pub fn public_function() {
}

fn private_function() {}

fn outerfunc() {
	x := 'From scope at outerfunc' // hides the global x

	scoped_local := fn () string {
		x := 'scope local'
		return 'scoped_local scope gives x = ' + x
	}
	println(scoped_local())

	scoped_nonlocal := fn [x] () string {
		return 'scoped_nonlocal scope gives x = ' + x
	}
	println(scoped_nonlocal())

	println(scoped_global())

	scoped_notdefinedlocally := fn [x] () string {
		return 'scoped_notdefinedlocally scope gives x = ' + x
	}
	println(scoped_notdefinedlocally())
}

fn scoped_global() string {
	return 'scoped_global scope gives x = ' + global_x
}

fn main() {
	public_function()
	private_function()
	outerfunc()
}
