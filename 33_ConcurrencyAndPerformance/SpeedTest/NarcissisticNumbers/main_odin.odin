// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Four ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
// The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
// tries each combination of digits once. The fourth also drops the combinations that cannot fit any more, and finds all 89
// narcissistic numbers. 60 digits are enough: 61 nines give a sum of only 60 digits, so no longer number can be narcissistic.
// The results go to stdout, the times to stderr.
package main

import "core:fmt"
import "core:slice"
import "core:strconv"
import "core:strings"
import "core:time"

// core:math has powers of floating-point numbers only.
int_pow :: proc(base: u64, exponent: int) -> u64 {
	result: u64 = 1
	for _ in 0 ..< exponent {
		result *= base
	}
	return result
}

powers :: proc(exponent: int) -> (power: [10]u64) {
	for &p, d in power {
		p = int_pow(u64(d), exponent)
	}
	return
}

// The numbers with this many digits are low <= n < high; 0 counts as a number with one digit.
limits :: proc(length: int) -> (low, high: u64) {
	return 0 if length == 1 else int_pow(10, length - 1), int_pow(10, length)
}

// Tests every number; takes the digits off with division and looks their powers up in a table.
by_division :: proc(max_len: int) -> (found: [dynamic]u64) {
	for length in 1 ..= max_len {
		power := powers(length)
		low, high := limits(length)
		for n in low ..< high {
			total: u64 = 0
			for rest := n; rest > 0; rest /= 10 {
				total += power[rest % 10]
			}
			if total == n {
				append(&found, n)
			}
		}
	}
	return
}

// Tests every number; reads the digits from its text and computes each power again.
by_text :: proc(max_len: int) -> (found: [dynamic]u64) {
	for n in 0 ..< int_pow(10, max_len) {
		buf: [32]u8
		text := strconv.write_uint(buf[:], n, 10)
		total: u64 = 0
		for c in text {
			total += int_pow(u64(c - '0'), len(text))
		}
		if total == n {
			append(&found, n)
		}
	}
	return
}

// The third method does not count digits in an array, as the Python version does, but in one 64-bit tally: four bits for
// each digit from 1 to 9 (enough for 15 places). Two combinations are then compared with one ==, and a table with the
// tallies of 0 to 999 handles three digits of a sum at a time. Zeros are not counted: the length of the sum settles them.
tally_digit :: proc(digit: int) -> u64 {
	return 0 if digit == 0 else 1 << uint(4 * digit)
}

Search :: struct {
	power:     [10]u64,
	tally_of:  [1000]u64,
	low, high: u64,
	found:     [dynamic]u64,
}

// A sum is narcissistic when its own digits are the combination that made it.
check :: proc(s: ^Search, total, tally: u64) {
	if total < s.low || total >= s.high {
		return
	}
	own: u64 = 0
	for rest := total; rest > 0; rest /= 1000 {
		own += s.tally_of[rest % 1000]
	}
	if own == tally {
		append(&s.found, total)
	}
}

// Adds `places` more digits, none larger than `digit`. Because `places` is a compile-time parameter ($), the compiler turns
// the recursion into nested loops, one for each place.
extend :: proc(s: ^Search, $places: int, digit: int, total, tally: u64) {
	#reverse for power, d in s.power[:digit + 1] {
		when places == 1 {
			check(s, total + power, tally + tally_digit(d))
		} else {
			extend(s, places - 1, d, total + power, tally + tally_digit(d))
		}
	}
}

// Searches the lengths from 1 to `length`.
search_lengths :: proc(s: ^Search, $length: int) {
	when length > 1 {
		search_lengths(s, length - 1)
	}
	s.power = powers(length)
	s.low, s.high = limits(length)
	extend(s, length, 9, 0, 0)
}

// Tries each combination of digits once.
by_combinations :: proc($max_len: int) -> [dynamic]u64 {
	s: Search
	for &t, n in s.tally_of {
		t = tally_digit(n / 100) + tally_digit(n / 10 % 10) + tally_digit(n % 10)
	}
	search_lengths(&s, max_len)
	slice.sort(s.found[:])
	return s.found
}

// Chooses how often each digit occurs, the nines first. The digits that are left can add between nothing and `places` times the
// next digit's power, so the sum lies between two limits. Where the limits start with the same digits, the sum starts with them
// too, and those digits must fit the combination. That drops nearly all of the combinations early.
// A sum has up to 60 digits, too many for 64 bits, so it is kept in four parts of 15 digits, the highest part first.
PARTS :: 4
PART_DIGITS :: 15
MAX_DIGITS :: PARTS * PART_DIGITS
PART_LIMIT :: 1_000_000_000_000_000

Sum :: [PARTS]u64

// Returns sum + times * power.
plus :: proc(sum, power: Sum, times: int) -> (result: Sum) {
	carry: u64 = 0
	#reverse for &part, i in result {
		value := sum[i] + power[i] * u64(times) + carry
		carry = value / PART_LIMIT
		part = value % PART_LIMIT
	}
	return
}

Fitting :: struct {
	unit:   [PART_DIGITS]u64, // what one of each digit in a part is worth: 10^14 to 1
	power:  [10]Sum,
	count:  [10]i8,
	length: int,
	found:  [dynamic]string, // with zeros in front, so that sorting texts sorts numbers
}

digit_at :: proc(f: ^Fitting, sum: ^Sum, place: int) -> int {
	return int(sum[place / PART_DIGITS] / f.unit[place % PART_DIGITS] % 10)
}

// Fills `places` more places with the digits from `digit` down to 0. The first `fixed` digits of the sum are known; `seen` says
// how often each digit is among them, and `small` how many of them are `digit` or less.
fill :: proc(f: ^Fitting, digit, places: int, total: Sum, fixed: int, seen: [10]i8, small: int) {
	total, fixed, seen, small := total, fixed, seen, small
	top := plus(total, f.power[digit], places)
	first := MAX_DIGITS - f.length // the place of the first digit; those before it must stay 0
	for ; fixed < MAX_DIGITS; fixed += 1 {
		d := digit_at(f, &total, fixed)
		if d != digit_at(f, &top, fixed) {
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
		seen[d] += 1
		if d > digit {
			if seen[d] > f.count[d] {
				return
			}
		} else {
			small += 1
			if small > places {
				return
			}
		}
	}
	if fixed == MAX_DIGITS { 	// the limits are equal, and every digit fits
		text := make([]u8, MAX_DIGITS)
		for &c, i in text {
			c = '0' + u8(digit_at(f, &total, i))
		}
		append(&f.found, string(text))
		return
	}
	least := int(seen[digit])
	small -= least
	for times in least ..= places - small {
		f.count[digit] = i8(times)
		fill(f, digit - 1, places - times, plus(total, f.power[digit], times), fixed, seen, small)
	}
}

by_fitting :: proc(max_len: int) -> [dynamic]string {
	f: Fitting
	for &u, i in f.unit {
		u = int_pow(10, PART_DIGITS - 1 - i)
	}
	for &p in f.power {
		p[PARTS - 1] = 1
	}
	for length in 1 ..= max_len {
		f.length = length
		for &p, d in f.power {
			p = plus({}, p, d)
		}
		fill(&f, 9, length, {}, 0, {}, 0)
	}
	slice.sort(f.found[:])
	for &text in f.found {
		text = text[min(len(text) - len(strings.trim_left(text, "0")), len(text) - 1):]
	}
	return f.found
}

report :: proc(name: string, search: proc(max_len: int) -> [dynamic]$T, max_len: int) {
	start := time.tick_now()
	found := search(max_len)
	ms := time.duration_milliseconds(time.tick_since(start))
	defer delete(found)
	fmt.printfln("%s, up to %d digits: %d found", name, max_len, len(found))
	for n, i in found {
		fmt.printf("%s%v", "" if i == 0 else " ", n)
	}
	fmt.println()
	fmt.eprintfln("%s, up to %d digits: %.3f ms", name, max_len, ms)
}

main :: proc() {
	report("Every number, by division", by_division, 6)
	report("Every number, by text", by_text, 6)
	report("Each combination of digits", proc(_: int) -> [dynamic]u64 {return by_combinations(6)}, 6)
	report("Each combination of digits", proc(_: int) -> [dynamic]u64 {return by_combinations(15)}, 15)
	report("Combinations that still fit", by_fitting, 15)
	report("Combinations that still fit", by_fitting, 60)
}
