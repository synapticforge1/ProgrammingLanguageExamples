// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Three ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
// The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
// tries each combination of digits once. The results go to stdout, the times to stderr.
// Note: `v` builds without optimization unless told to; build a speed test with `v -prod`.
import math
import time

// Tests every number; takes the digits off with division and looks their powers up in a table.
fn by_division(max_len int) []i64 {
	mut found := []i64{}
	for length in 1 .. max_len + 1 {
		power := []i64{len: 10, init: math.powi(index, length)}
		first := if length == 1 { i64(0) } else { math.powi(10, length - 1) }
		for n in first .. math.powi(10, length) {
			mut rest := n
			mut total := i64(0)
			for rest > 0 {
				total += power[rest % 10]
				rest /= 10
			}
			if total == n {
				found << n
			}
		}
	}
	return found
}

// Tests every number; reads the digits from its text and computes each power again.
fn by_text(max_len int) []i64 {
	mut found := []i64{}
	for n in i64(0) .. math.powi(10, max_len) {
		text := n.str()
		mut total := i64(0)
		for c in text {
			total += math.powi(c - `0`, text.len)
		}
		if total == n {
			found << n
		}
	}
	return found
}

// every sum is read as 15 digits, with zeros in front
const width = 15

// Tries each combination of digits once: a sum is narcissistic when its own digits are the combination that made it.
// Unlike Python, a step chooses how often one digit occurs, and the ten digit counts are packed into one u64, 4 bits each.
// A table gives the packed counts of three digits at once, so the check is a few additions and one comparison.
struct Combinations {
mut:
	counts_of [1000]u64 // the packed digit counts of 000 to 999
	power     [10]i64
	length    int
	found     []i64
}

fn one(digit int) u64 {
	return u64(1) << (4 * digit)
}

fn by_combinations(max_len int) []i64 {
	mut c := Combinations{}
	for i in 0 .. 1000 {
		c.counts_of[i] = one(i % 10) + one(i / 10 % 10) + one(i / 100)
	}
	for length in 1 .. max_len + 1 {
		c.length = length
		for d in 0 .. 10 {
			c.power[d] = math.powi(d, length)
		}
		c.extend(length, 9, 0, u64(width - length))
	}
	c.found.sort()
	return c.found
}

// Fills `places` more places with the digits from `digit` down to 0.
// `direct_array_access` turns the bounds checks off: 42 ms, not 65.
@[direct_array_access]
fn (mut c Combinations) extend(places int, digit int, start_total i64, start_counts u64) {
	mut total := start_total
	mut counts := start_counts
	power := c.power[digit]
	step := one(digit)
	for left := places; left >= 0; left-- {
		if digit == 1 {
			// After the ones, the places that are left hold zeros, which add nothing to the sum.
			c.check(total, counts + u64(left))
		} else {
			c.extend(left, digit - 1, total, counts)
		}
		total += power
		counts += step
	}
}

@[direct_array_access]
fn (mut c Combinations) check(total i64, counts u64) {
	low := total % 1_000_000_000
	high := total / 1_000_000_000
	own := c.counts_of[low % 1000] + c.counts_of[low / 1000 % 1000] + c.counts_of[low / 1_000_000] +
		c.counts_of[high % 1000] + c.counts_of[high / 1000 % 1000]
	// The counts include the zeros in front, so the length is tested too.
	if own == counts && total.str().len == c.length {
		c.found << total
	}
}

fn report(name string, search fn (int) []i64, max_len int) {
	watch := time.new_stopwatch()
	found := search(max_len)
	ms := f64(watch.elapsed().nanoseconds()) / 1e6
	println('${name}, up to ${max_len} digits: ${found.len} found')
	println(found.map(it.str()).join(' '))
	eprintln('${name}, up to ${max_len} digits: ${ms:.3f} ms')
}

fn main() {
	report('Every number, by division', by_division, 6)
	report('Every number, by text', by_text, 6)
	report('Each combination of digits', by_combinations, 6)
	report('Each combination of digits', by_combinations, 15)
}
