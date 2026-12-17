// Rosetta Code: Null object - https://rosettacode.org/wiki/Null_object
// Rosetta Code's V entry only lists default values (V has no null). Task text: GFDL 1.3. See ATTRIBUTION.md.
// V has no null object; the program uses an Option holding none, the closest equivalent.
fn main() {
	x := ?int(none)
	if x == none {
		println('x is None')
	}
}
