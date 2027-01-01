// Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Calculates the first digits of pi in three ways. The first two bring out the digits one after another and need only ordinary
// whole numbers. The third adds up a fast series with very large whole numbers and gets all digits at the end.
// The results go to stdout, the times to stderr.
package main

import "core:c"
import "core:fmt"
import "core:strings"
import "core:time"

BILLION :: 1_000_000_000

// The spigot of Stanley Rabinowitz and Stan Wagon. Pi is 2 + 1/3 * (2 + 2/5 * (2 + 3/7 * (2 + ...))): a number whose digits are
// all 2 when place i is worth i / (2 * i + 1) of the place before it. Each pass multiplies it by 10, which brings out one digit
// of pi. A digit can still change because of a later one, so this makes 10 more digits than needed.
one_digit_at_a_time :: proc(n: int) -> string {
	passes := i32(n + 10)
	rest := make([]i32, passes * 10 / 3 + 10)
	defer delete(rest)
	for &number in rest {
		number = 2
	}
	digits := make([]u8, passes)
	for done in 0 ..< passes {
		carry: i32 = 0
		for i := i32(len(rest)) - 1; i > 0; i -= 1 {
			number := rest[i] * 10 + carry
			rest[i] = number % (2 * i + 1)
			carry = number / (2 * i + 1) * i
		}
		number := rest[0] * 10 + carry
		digit := number / 10
		rest[0] = number % 10
		// A digit of 10 means that the one before it is 1 too low, and a 9 that gets 1 more becomes 0.
		if digit == 10 {
			digit = 0
			last := done - 1
			for digits[last] == '9' {
				digits[last] = '0'
				last -= 1
			}
			digits[last] += 1
		}
		digits[done] = u8('0' + digit)
	}
	return string(digits[:n])
}

// The same spigot, times 1,000,000,000 in each pass, which brings out nine digits. Nine digits need 30 places, so each pass can
// leave out the last 30 places of the one before. The last group is a spare one.
nine_digits_at_a_time :: proc(n: int) -> string {
	passes := (n + 7) / 9 + 1
	rest := make([]u32, passes * 30 + 10)
	defer delete(rest)
	for &number in rest {
		number = 2
	}
	groups := make([]u64, passes)
	defer delete(groups)
	for done in 0 ..< passes {
		carry: u64 = 0
		for i := u64(passes - done) * 30 + 9; i > 0; i -= 1 {
			number := u64(rest[i]) * BILLION + carry
			whole := number / (2 * i + 1)
			rest[i] = u32(number - whole * (2 * i + 1))
			carry = whole * i
		}
		if done == 0 {
			carry += 2 * BILLION // the first group is 3141592653
		} else if carry >= BILLION {
			carry -= BILLION
			last := done - 1
			for groups[last] == BILLION - 1 {
				groups[last] = 0
				last -= 1
			}
			groups[last] += 1
		}
		groups[done] = carry
	}
	digits := strings.builder_make()
	for group in groups {
		fmt.sbprintf(&digits, "%09d", group)
	}
	return strings.to_string(digits)[:n]
}

// The functions of GMP, a library for large whole numbers, that this program uses. An mpz_t is a number of any size.
Mpz :: struct {
	allocated, size: c.int,
	limbs:           rawptr,
}

foreign import gmp "system:gmp"

@(default_calling_convention = "c", link_prefix = "__gmpz_")
foreign gmp {
	init :: proc(x: ^Mpz) ---
	clear :: proc(x: ^Mpz) ---
	@(link_name = "__gmpz_import")
	import_words :: proc(x: ^Mpz, count: uint, order: c.int, size: uint, endian: c.int, nails: uint, from: ^u64) ---
	mul :: proc(x, a, b: ^Mpz) ---
	addmul :: proc(x, a, b: ^Mpz) ---
	submul :: proc(x, a, b: ^Mpz) ---
	ui_pow_ui :: proc(x: ^Mpz, base, exponent: c.ulong) ---
	sqrt :: proc(x, a: ^Mpz) ---
	tdiv_q :: proc(x, a, b: ^Mpz) ---
	get_str :: proc(text: [^]u8, base: c.int, x: ^Mpz) -> cstring ---
}

// mpz_set_ui takes only 32 bits on Windows; this takes 64 everywhere.
set :: proc(number: ^Mpz, value: u64) {
	value := value
	import_words(number, 1, -1, 8, 0, 0, &value)
}

big :: proc(value: u64) -> (number: Mpz) {
	init(&number)
	set(&number, value)
	return
}

// Adds up the terms a..b-1 of the series of David and Gregory Chudnovsky, as one fraction t / q. p is what the terms after them
// have in common. Two halves are added as fractions, so that most of the work is a few multiplications of very large numbers.
add_terms :: proc(a, b: u64) -> (p, q, t: Mpz) {
	if b - a <= 32 {
		p, q, t = big(1), big(1), big(0)
		factor := big(0)
		defer clear(&factor)
		for k in a ..< b {
			if k > 0 {
				set(&factor, (6 * k - 5) * (2 * k - 1) * (6 * k - 1))
				mul(&p, &p, &factor)
				for value in ([2]u64{k * k * k, 10939058860032000}) {
					set(&factor, value)
					mul(&q, &q, &factor)
					mul(&t, &t, &factor)
				}
			}
			set(&factor, 545140134 * k + 13591409)
			if k % 2 == 1 {
				submul(&t, &p, &factor)
			} else {
				addmul(&t, &p, &factor)
			}
		}
		return
	}
	middle := (a + b) / 2
	p, q, t = add_terms(a, middle)
	p2, q2, t2 := add_terms(middle, b)
	mul(&t, &t, &q2)
	addmul(&t, &p, &t2)
	mul(&p, &p, &p2)
	mul(&q, &q, &q2)
	clear(&p2)
	clear(&q2)
	clear(&t2)
	return
}

// Every term of the series gives 14 more digits. Pi is 426880 * sqrt(10005) / sum.
all_at_once :: proc(n: int) -> string {
	p, q, t := add_terms(0, u64(n) / 14 + 2)
	root, factor := big(0), big(10005)
	ui_pow_ui(&root, 10, c.ulong(2 * n + 10))
	mul(&root, &root, &factor)
	sqrt(&root, &root) // has 6 digits more than needed
	mul(&q, &q, &root)
	set(&factor, 426880)
	mul(&q, &q, &factor)
	set(&factor, 1_000_000)
	mul(&t, &t, &factor)
	tdiv_q(&q, &q, &t)
	digits := make([]u8, n + 2)
	get_str(raw_data(digits), 10, &q)
	for number in ([]^Mpz{&p, &q, &t, &root, &factor}) {
		clear(number)
	}
	return string(digits[:n])
}

report :: proc(name: string, n: int, pi_digits: proc(n: int) -> string) {
	start := time.tick_now()
	digits := pi_digits(n)
	ms := time.duration_milliseconds(time.tick_since(start))
	defer delete(digits)
	sum := 0
	for digit in digits {
		sum += int(digit - '0')
	}
	fmt.printfln("%s, %d digits: ends in %s, sum of the digits = %d", name, n, digits[n - 10:], sum)
	fmt.eprintfln("%s, %d digits: %.3f ms", name, n, ms)
}

main :: proc() {
	report("One digit at a time", 1000, one_digit_at_a_time)
	report("Nine digits at a time", 1000, nine_digits_at_a_time)
	report("All at once", 1000, all_at_once)
	report("All at once", 10000, all_at_once)
}
