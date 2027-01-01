// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Three ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
// The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
// tries each combination of digits once. The results go to stdout, the times to stderr.
package main

import "core:fmt"
import "core:slice"
import "core:strconv"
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

report :: proc(name: string, search: proc(max_len: int) -> [dynamic]u64, max_len: int) {
	start := time.tick_now()
	found := search(max_len)
	ms := time.duration_milliseconds(time.tick_since(start))
	defer delete(found)
	fmt.printfln("%s, up to %d digits: %d found", name, max_len, len(found))
	for n, i in found {
		fmt.printf("%s%d", "" if i == 0 else " ", n)
	}
	fmt.println()
	fmt.eprintfln("%s, up to %d digits: %.3f ms", name, max_len, ms)
}

main :: proc() {
	report("Every number, by division", by_division, 6)
	report("Every number, by text", by_text, 6)
	report("Each combination of digits", proc(_: int) -> [dynamic]u64 {return by_combinations(6)}, 6)
	report("Each combination of digits", proc(_: int) -> [dynamic]u64 {return by_combinations(15)}, 15)
}
