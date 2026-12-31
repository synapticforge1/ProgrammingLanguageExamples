// Rosetta Code: Verify distribution uniformity/Naive - https://rosettacode.org/wiki/Verify_distribution_uniformity/Naive
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Shared data (D29): the five-sided dice come from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, face = 1 + the whole part of state * 5 / 2147483647), one state for both runs.
module main

const m = i64(2147483647)

struct Minstd {
mut:
	state i64 = 1
}

// "given"
fn (mut r Minstd) dice5() int {
	r.state = r.state * 48271 % m
	return int(r.state * 5 / m) + 1
}

// function specified by task "Verify distribution uniformity/Naive"
//
// Parameter "f" is expected to return a random integer in the range 1..n.
// (Values out of range will cause an unceremonious crash.)
// "Max" is returned as an "indication of distribution achieved."
// It is the maximum delta observed from the count representing a perfectly
// uniform distribution.
// Also returned is a boolean, true if "max" is not more than threshold
// parameter "delta," given in percent of the expected count.
fn dist_check(f fn () int, n int, repeats int, delta f64) (int, bool) {
	mut max := 0
	mut count := []int{len: n}
	for _ in 0 .. repeats {
		count[f() - 1]++
	}
	expected := repeats / n
	max_error := int(f64(expected) * delta / 100)
	println('Repetitions = ${repeats}, Expected = ${expected}')
	println('Tolerance = ${delta}%, Max Error = ${max_error}\n')
	println('Integer   Occurrences   Error  Acceptable')
	for i, c in count {
		error := if c > expected { c - expected } else { expected - c }
		if error > max {
			max = error
		}
		println('  ${i + 1}        ${c:5}      ${error:5}     ${yes_no(error <= max_error)}')
	}
	return max, max <= max_error
}

fn yes_no(b bool) string {
	return if b { 'Yes' } else { 'No' }
}

fn main() {
	mut r := &Minstd{}
	dice5 := fn [mut r] () int {
		return r.dice5()
	}
	_, flat_enough := dist_check(dice5, 5, 1000000, 0.5)
	println('\nAcceptable overall: ${yes_no(flat_enough)}')
	println('')
	_, flat_enough2 := dist_check(dice5, 5, 100000, 0.5)
	println('\nAcceptable overall: ${yes_no(flat_enough2)}')
}
