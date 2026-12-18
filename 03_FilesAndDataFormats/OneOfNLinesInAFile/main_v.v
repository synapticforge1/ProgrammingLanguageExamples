// Rosetta Code: One of n lines in a file - https://rosettacode.org/wiki/One_of_n_lines_in_a_file
// Adapted from the Rosetta Code V (Vlang) solution (GFDL 1.3), updated for the shared minstd generator and test data. See ATTRIBUTION.md.
// One of n lines in a file, in V.
// Reservoir sampling for a single line: keep line 1, then for
// each following line i, replace the current choice with
// probability 1/i. one_of_n(n) returns the chosen 1-based line
// number after a simulated single pass over an n-line file. The
// million-run simulation over a 10-line file uses the Park-Miller
// "minstd" generator, the same in every language: state starts at 1.

struct Minstd {
mut:
	state u64
}

fn (mut r Minstd) randrange(n int) int {
	r.state = r.state * 48271 % 2147483647
	return int(r.state % u64(n))
}

fn one_of_n(n int, mut rng Minstd) int {
	mut choice := 1
	for i in 2 .. n + 1 {
		if rng.randrange(i) == 0 {
			choice = i
		}
	}
	return choice
}

fn main() {
	mut rng := Minstd{
		state: 1
	}
	mut counts := []int{len: 11}
	runs := 1000000
	for _ in 0 .. runs {
		counts[one_of_n(10, mut rng)]++
	}
	println(counts[1..])
}
