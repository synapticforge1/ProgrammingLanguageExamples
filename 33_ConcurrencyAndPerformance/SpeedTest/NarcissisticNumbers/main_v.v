// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Four ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
// The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
// tries each combination of digits once. The fourth also drops the combinations that cannot fit any more, and finds all 89
// narcissistic numbers. 60 digits are enough: 61 nines give a sum of only 60 digits, so no longer number can be narcissistic.
// The results go to stdout, the times to stderr.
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

// Chooses how often each digit occurs, the nines first. The digits that are left can add between nothing and `places` times the
// next digit's power, so the sum lies between two limits. Where the limits start with the same digits, the sum starts with them
// too, and those digits must fit the combination. That drops nearly all of the combinations early.
// A sum has up to 60 digits, too many for 64 bits, so it is kept in four parts of 15 digits, the highest part first.
const parts = 4
const part_digits = 15
const max_digits = parts * part_digits
const part_limit = u64(1_000_000_000_000_000)

struct Sum {
mut:
	part [4]u64
}

struct Fitting {
mut:
	unit   [15]u64 // what one of each digit in a part is worth: 10^14 to 1
	power  [10]Sum
	count  [10]i8
	length int
	found  []string // with zeros in front, so that sorting texts sorts numbers
}

// plus returns sum + times * power.
@[direct_array_access; inline]
fn (sum &Sum) plus(power &Sum, times int) Sum {
	mut result := Sum{}
	mut carry := u64(0)
	for i := parts - 1; i >= 0; i-- {
		value := sum.part[i] + power.part[i] * u64(times) + carry
		carry = value / part_limit
		result.part[i] = value % part_limit
	}
	return result
}

@[direct_array_access; inline]
fn (f &Fitting) digit_at(sum &Sum, place int) int {
	return int(sum.part[place / part_digits] / f.unit[place % part_digits] % 10)
}

// Fills `places` more places with the digits from `digit` down to 0. The first `fixed` digits of the sum are known; `seen` says
// how often each digit is among them, and `small` how many of them are `digit` or less.
@[direct_array_access]
fn (mut f Fitting) fill(digit int, places int, total &Sum, start int, before &[10]i8, others int) {
	top := total.plus(&f.power[digit], places)
	first := max_digits - f.length // the place of the first digit; those before it must stay 0
	mut fixed := start
	mut seen := *before
	mut small := others
	for ; fixed < max_digits; fixed++ {
		d := f.digit_at(total, fixed)
		if d != f.digit_at(&top, fixed) {
			break
		}
		if fixed < first {
			if d != 0 {
				return
			}
			continue
		}
		if d == 0 && fixed == first && f.length > 1 {
			return
		}
		seen[d]++
		if d > digit {
			if seen[d] > f.count[d] {
				return
			}
		} else {
			small++
			if small > places {
				return
			}
		}
	}
	if fixed == max_digits { // the limits are equal, and every digit fits
		f.found << []u8{len: max_digits, init: u8(`0` + f.digit_at(total, index))}.bytestr()
		return
	}
	least := int(seen[digit])
	small -= least
	for times := least; times <= places - small; times++ {
		f.count[digit] = i8(times)
		next := total.plus(&f.power[digit], times)
		f.fill(digit - 1, places - times, &next, fixed, &seen, small)
	}
}

fn by_fitting(max_len int) []string {
	mut f := Fitting{}
	for i in 0 .. part_digits {
		f.unit[i] = u64(math.powi(10, part_digits - 1 - i))
	}
	for d in 0 .. 10 {
		f.power[d].part[parts - 1] = 1
	}
	zero := Sum{}
	none_seen := [10]i8{}
	for length in 1 .. max_len + 1 {
		f.length = length
		for d in 0 .. 10 {
			f.power[d] = zero.plus(&f.power[d], d)
		}
		f.fill(9, length, &zero, 0, &none_seen, 0)
	}
	f.found.sort()
	return f.found.map(it[..max_digits - 1].trim_left('0') + it[max_digits - 1..])
}

fn texts(numbers []i64) []string {
	return numbers.map(it.str())
}

fn report(name string, search fn (int) []string, max_len int) {
	watch := time.new_stopwatch()
	found := search(max_len)
	ms := f64(watch.elapsed().nanoseconds()) / 1e6
	println('${name}, up to ${max_len} digits: ${found.len} found')
	println(found.join(' '))
	eprintln('${name}, up to ${max_len} digits: ${ms:.3f} ms')
}

fn main() {
	report('Every number, by division', |n| texts(by_division(n)), 6)
	report('Every number, by text', |n| texts(by_text(n)), 6)
	report('Each combination of digits', |n| texts(by_combinations(n)), 6)
	report('Each combination of digits', |n| texts(by_combinations(n)), 15)
	report('Combinations that still fit', by_fitting, 15)
	report('Combinations that still fit', by_fitting, 60)
}
