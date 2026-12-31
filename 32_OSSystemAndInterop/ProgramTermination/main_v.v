// Rosetta Code: Program termination - https://rosettacode.org/wiki/Program_termination
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared output (D41: cleanup, then exit with status 0). See ATTRIBUTION.md.
// Cleanup is an at_exit callback; exit(0) runs it, so the line after exit never prints.
// Note (V 0.5.3): V runs a function named cleanup by itself at exit, so with at_exit it would run twice; hence the other name.
fn on_exit() {
	println('Cleanup: exit handler ran')
}

fn main() {
	problem := true
	at_exit(on_exit) or {}
	println('The program is running')
	if problem {
		println('A problem occurred: exiting early with status 0')
		exit(0)
	}
	println("This line won't be printed")
}
