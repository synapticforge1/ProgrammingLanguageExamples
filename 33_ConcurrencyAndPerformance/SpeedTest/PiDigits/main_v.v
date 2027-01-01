// Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Calculates the first digits of pi in three ways. The first two bring out the digits one after another and need only ordinary
// whole numbers. The third adds up a fast series with very large whole numbers and gets all digits at the end.
// The results go to stdout, the times to stderr.
// Note: `v` builds without optimization unless told to; build a speed test with `v -prod`.
import strings
import time

#flag -lgmp
#include <gmp.h>

const billion = u64(1_000_000_000)

// The spigot of Stanley Rabinowitz and Stan Wagon. Pi is 2 + 1/3 * (2 + 2/5 * (2 + 3/7 * (2 + ...))): a number whose digits are
// all 2 when place i is worth i / (2 * i + 1) of the place before it. Each pass multiplies it by 10, which brings out one digit
// of pi. A digit can still change because of a later one, so this makes 10 more digits than needed.
fn one_digit_at_a_time(n int) string {
	passes := i32(n + 10)
	places := passes * 10 / 3 + 10
	mut rest := []i32{len: int(places), init: 2}
	mut digits := []u8{len: int(passes)}
	for done in 0 .. passes {
		mut carry := i32(0)
		for i := places - 1; i > 0; i-- {
			number := rest[i] * 10 + carry
			rest[i] = number % (2 * i + 1)
			carry = number / (2 * i + 1) * i
		}
		number := rest[0] * 10 + carry
		mut digit := number / 10
		rest[0] = number % 10
		// A digit of 10 means that the one before it is 1 too low, and a 9 that gets 1 more becomes 0.
		if digit == 10 {
			digit = 0
			mut last := done - 1
			for digits[last] == `9` {
				digits[last] = `0`
				last--
			}
			digits[last]++
		}
		digits[done] = u8(`0` + digit)
	}
	return digits[..n].bytestr()
}

// The same spigot, times 1,000,000,000 in each pass, which brings out nine digits. Nine digits need 30 places, so each pass can
// leave out the last 30 places of the one before. The last group is a spare one.
fn nine_digits_at_a_time(n int) string {
	passes := (n + 7) / 9 + 1
	mut rest := []u32{len: passes * 30 + 10, init: 2}
	mut groups := []u64{len: passes}
	for done in 0 .. passes {
		mut carry := u64(0)
		for i := u64(passes - done) * 30 + 9; i > 0; i-- {
			number := u64(rest[i]) * billion + carry
			whole := number / (2 * i + 1)
			rest[i] = u32(number - whole * (2 * i + 1))
			carry = whole * i
		}
		if done == 0 {
			carry += 2 * billion // the first group is 3141592653
		} else if carry >= billion {
			carry -= billion
			mut last := done - 1
			for groups[last] == billion - 1 {
				groups[last] = 0
				last--
			}
			groups[last]++
		}
		groups[done] = carry
	}
	mut digits := strings.new_builder(n + 20)
	for group in groups {
		digits.write_string('${group:09}')
	}
	return digits.str()[..n]
}

// The functions of GMP, a library for large whole numbers, that this program uses. An mpz_t is a number of any size.
@[typedef]
struct C.mpz_t {}

fn C.mpz_init(x C.mpz_t)
fn C.mpz_clear(x C.mpz_t)
fn C.mpz_import(x C.mpz_t, count uint, order i32, size uint, endian i32, nails uint, from &u64)
fn C.mpz_mul(x C.mpz_t, a C.mpz_t, b C.mpz_t)
fn C.mpz_addmul(x C.mpz_t, a C.mpz_t, b C.mpz_t)
fn C.mpz_submul(x C.mpz_t, a C.mpz_t, b C.mpz_t)
fn C.mpz_ui_pow_ui(x C.mpz_t, base u64, exponent u64)
fn C.mpz_sqrt(x C.mpz_t, a C.mpz_t)
fn C.mpz_tdiv_q(x C.mpz_t, a C.mpz_t, b C.mpz_t)
fn C.mpz_get_str(text &char, base i32, x C.mpz_t) &char

struct Big {
	number C.mpz_t
}

fn big(value u64) &Big {
	b := &Big{}
	C.mpz_init(b.number)
	b.set(value)
	return b
}

// mpz_set_ui takes only 32 bits on Windows; this takes 64 everywhere.
fn (b &Big) set(value u64) {
	C.mpz_import(b.number, 1, -1, 8, 0, 0, &value)
}

fn (b &Big) multiply(by &Big) {
	C.mpz_mul(b.number, b.number, by.number)
}

fn (b &Big) clear() {
	C.mpz_clear(b.number)
}

// Adds up the terms a..b-1 of the series of David and Gregory Chudnovsky, as one fraction t / q. p is what the terms after them
// have in common. Two halves are added as fractions, so that most of the work is a few multiplications of very large numbers.
fn add_terms(a u64, b u64) (&Big, &Big, &Big) {
	if b - a <= 32 {
		p, q, t, factor := big(1), big(1), big(0), big(0)
		for k in a .. b {
			if k > 0 {
				factor.set((6 * k - 5) * (2 * k - 1) * (6 * k - 1))
				p.multiply(factor)
				for value in [k * k * k, u64(10939058860032000)]! {
					factor.set(value)
					q.multiply(factor)
					t.multiply(factor)
				}
			}
			factor.set(545140134 * k + 13591409)
			if k % 2 == 1 {
				C.mpz_submul(t.number, p.number, factor.number)
			} else {
				C.mpz_addmul(t.number, p.number, factor.number)
			}
		}
		factor.clear()
		return p, q, t
	}
	middle := (a + b) / 2
	p, q, t := add_terms(a, middle)
	p2, q2, t2 := add_terms(middle, b)
	t.multiply(q2)
	C.mpz_addmul(t.number, p.number, t2.number)
	p.multiply(p2)
	q.multiply(q2)
	p2.clear()
	q2.clear()
	t2.clear()
	return p, q, t
}

// Every term of the series gives 14 more digits. Pi is 426880 * sqrt(10005) / sum.
fn all_at_once(n int) string {
	p, q, t := add_terms(0, u64(n) / 14 + 2)
	root, factor := big(0), big(10005)
	C.mpz_ui_pow_ui(root.number, 10, u64(2 * n + 10))
	root.multiply(factor)
	C.mpz_sqrt(root.number, root.number) // has 6 digits more than needed
	q.multiply(root)
	factor.set(426880)
	q.multiply(factor)
	factor.set(1_000_000)
	t.multiply(factor)
	C.mpz_tdiv_q(q.number, q.number, t.number)
	mut digits := []u8{len: n + 2}
	C.mpz_get_str(&char(digits.data), 10, q.number)
	for number in [p, q, t, root, factor] {
		number.clear()
	}
	return digits[..n].bytestr()
}

fn report(name string, n int, pi_digits fn (int) string) {
	watch := time.new_stopwatch()
	digits := pi_digits(n)
	ms := f64(watch.elapsed().nanoseconds()) / 1e6
	mut sum := 0
	for digit in digits {
		sum += int(digit - `0`)
	}
	println('${name}, ${n} digits: ends in ${digits[n - 10..]}, sum of the digits = ${sum}')
	eprintln('${name}, ${n} digits: ${ms:.3f} ms')
}

fn main() {
	report('One digit at a time', 1000, one_digit_at_a_time)
	report('Nine digits at a time', 1000, nine_digits_at_a_time)
	report('All at once', 1000, all_at_once)
	report('All at once', 10000, all_at_once)
}
