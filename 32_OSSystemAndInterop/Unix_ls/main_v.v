// Rosetta Code: Unix/ls - https://rosettacode.org/wiki/Unix/ls
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to print one sorted name per line. See ATTRIBUTION.md.
import os

fn main() {
	mut contents := os.ls('.') or { panic(err) }
	contents.sort()
	for name in contents {
		println(name)
	}
}
