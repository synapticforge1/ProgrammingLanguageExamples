// Rosetta Code: Program termination - https://rosettacode.org/wiki/Program_termination
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared output (D41: cleanup, then exit with status 0). See ATTRIBUTION.md.
// Cleanup is an at_exit callback; exit(0) runs it, so the line after exit never prints.
fn cleanup() {
	println('Cleanup: exit handler ran')
}

fn main() {
	problem := true
	// Note (V 0.5.3): a bug runs at_exit handlers twice after exit(0), so the cleanup line prints twice.
	at_exit(cleanup) or {}
	println('The program is running')
	if problem {
		println('A problem occurred: exiting early with status 0')
		exit(0)
	}
	println("This line won't be printed")
}
