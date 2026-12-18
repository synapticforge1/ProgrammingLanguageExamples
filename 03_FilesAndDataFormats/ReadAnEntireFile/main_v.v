// Rosetta Code: Read entire file - https://rosettacode.org/wiki/Read_entire_file
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed: reads the shared rsc/input.txt instead of writing its own entire.txt first.
import os

fn main() {
	path := 'rsc/input.txt'
	// whole contents as one string
	text := os.read_file(path) or { panic(err) }
	println(text)
}
