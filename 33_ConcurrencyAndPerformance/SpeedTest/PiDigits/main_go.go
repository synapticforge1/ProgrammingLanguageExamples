// Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Calculates the first digits of pi in three ways. The first two bring out the digits one after another and need only ordinary
// whole numbers. The third adds up a fast series with very large whole numbers and gets all digits at the end.
// The results go to stdout, the times to stderr.
package main

/*
#cgo LDFLAGS: -lgmp
#include <stdlib.h>

// The functions of GMP, a library for large whole numbers, that this program uses. TinyGo cannot read them from gmp.h, where they are
// macros.
typedef struct { int allocated, size; void *limbs; } mpz;
void __gmpz_init(mpz *x);
void __gmpz_clear(mpz *x);
void __gmpz_import(mpz *x, size_t count, int order, size_t size, int endian, size_t nails, const void *from);
void __gmpz_mul(mpz *x, const mpz *a, const mpz *b);
void __gmpz_addmul(mpz *x, const mpz *a, const mpz *b);
void __gmpz_submul(mpz *x, const mpz *a, const mpz *b);
void __gmpz_ui_pow_ui(mpz *x, unsigned long base, unsigned long exponent);
void __gmpz_sqrt(mpz *x, const mpz *a);
void __gmpz_tdiv_q(mpz *x, const mpz *a, const mpz *b);
char *__gmpz_get_str(char *text, int base, const mpz *x);
*/
import "C"

import (
	"fmt"
	"os"
	"strings"
	"time"
	"unsafe"
)

const billion = 1_000_000_000

// The spigot of Stanley Rabinowitz and Stan Wagon. Pi is 2 + 1/3 * (2 + 2/5 * (2 + 3/7 * (2 + ...))): a number whose digits are
// all 2 when place i is worth i / (2 * i + 1) of the place before it. Each pass multiplies it by 10, which brings out one digit
// of pi. A digit can still change because of a later one, so this makes 10 more digits than needed.
func oneDigitAtATime(n int) string {
	passes := n + 10
	rest := make([]uint32, passes*10/3+10)
	for i := range rest {
		rest[i] = 2
	}
	digits := make([]byte, passes)
	for done := range digits {
		carry := uint32(0)
		for i := len(rest) - 1; i > 0; i-- {
			odd := uint32(2*i + 1)
			number := rest[i]*10 + carry
			rest[i] = number % odd
			carry = number / odd * uint32(i)
		}
		number := rest[0]*10 + carry
		digit := number / 10
		rest[0] = number % 10
		// A digit of 10 means that the one before it is 1 too low, and a 9 that gets 1 more becomes 0.
		if digit == 10 {
			digit = 0
			last := done - 1
			for digits[last] == '9' {
				digits[last] = '0'
				last--
			}
			digits[last]++
		}
		digits[done] = '0' + byte(digit)
	}
	return string(digits[:n])
}

// The same spigot, times 1,000,000,000 in each pass, which brings out nine digits. Nine digits need 30 places, so each pass can
// leave out the last 30 places of the one before. The last group is a spare one.
func nineDigitsAtATime(n int) string {
	passes := (n+7)/9 + 1
	rest := make([]uint32, passes*30+10)
	for i := range rest {
		rest[i] = 2
	}
	groups := make([]uint64, passes)
	for done := range groups {
		carry := uint64(0)
		for i := (passes-done)*30 + 9; i > 0; i-- {
			odd := uint64(2*i + 1)
			number := uint64(rest[i])*billion + carry
			whole := number / odd
			rest[i] = uint32(number - whole*odd)
			carry = whole * uint64(i)
		}
		if done == 0 {
			carry += 2 * billion // the first group is 3141592653
		} else if carry >= billion {
			carry -= billion
			last := done - 1
			for groups[last] == billion-1 {
				groups[last] = 0
				last--
			}
			groups[last]++
		}
		groups[done] = carry
	}
	var digits strings.Builder
	for _, group := range groups {
		fmt.Fprintf(&digits, "%09d", group)
	}
	return digits.String()[:n]
}

// A number of GMP in memory that C manages.
type mpz = *C.mpz

func newMpz(value uint64) mpz {
	number := mpz(C.malloc(C.size_t(unsafe.Sizeof(C.mpz{}))))
	C.__gmpz_init(number)
	set(number, value)
	return number
}

func free(numbers ...mpz) {
	for _, number := range numbers {
		C.__gmpz_clear(number)
		C.free(unsafe.Pointer(number))
	}
}

// mpz_set_ui takes only 32 bits on Windows; this takes 64 everywhere.
func set(number mpz, value uint64) {
	C.__gmpz_import(number, 1, -1, 8, 0, 0, unsafe.Pointer(&value))
}

func multiply(number, by mpz) { C.__gmpz_mul(number, number, by) }

// Adds up the terms a..b-1 of the series of David and Gregory Chudnovsky, as one fraction t / q. p is what the terms after them
// have in common. Two halves are added as fractions, so that most of the work is a few multiplications of very large numbers.
func addTerms(a, b uint64) (p, q, t mpz) {
	if b-a <= 32 {
		p, q, t = newMpz(1), newMpz(1), newMpz(0)
		factor := newMpz(0)
		defer free(factor)
		for k := a; k < b; k++ {
			if k > 0 {
				set(factor, (6*k-5)*(2*k-1)*(6*k-1))
				multiply(p, factor)
				for _, value := range [2]uint64{k * k * k, 10939058860032000} {
					set(factor, value)
					multiply(q, factor)
					multiply(t, factor)
				}
			}
			set(factor, 545140134*k+13591409)
			if k%2 == 1 {
				C.__gmpz_submul(t, p, factor)
			} else {
				C.__gmpz_addmul(t, p, factor)
			}
		}
		return
	}
	middle := (a + b) / 2
	p, q, t = addTerms(a, middle)
	p2, q2, t2 := addTerms(middle, b)
	defer free(p2, q2, t2)
	multiply(t, q2)
	C.__gmpz_addmul(t, p, t2)
	multiply(p, p2)
	multiply(q, q2)
	return
}

// Every term of the series gives 14 more digits. Pi is 426880 * sqrt(10005) / sum.
func allAtOnce(n int) string {
	p, q, t := addTerms(0, uint64(n)/14+2)
	root, factor := newMpz(0), newMpz(10005)
	defer free(p, q, t, root, factor)
	C.__gmpz_ui_pow_ui(root, 10, C.ulong(2*n+10))
	multiply(root, factor)
	C.__gmpz_sqrt(root, root) // has 6 digits more than needed
	multiply(q, root)
	set(factor, 426880)
	multiply(q, factor)
	set(factor, 1_000_000)
	multiply(t, factor)
	C.__gmpz_tdiv_q(q, q, t)
	digits := make([]byte, n+2)
	C.__gmpz_get_str((*C.char)(unsafe.Pointer(&digits[0])), 10, q)
	return string(digits[:n])
}

func report(name string, n int, piDigits func(int) string) {
	start := time.Now()
	digits := piDigits(n)
	ms := float64(time.Since(start).Nanoseconds()) / 1e6
	sum := 0
	for _, digit := range digits {
		sum += int(digit - '0')
	}
	fmt.Printf("%s, %d digits: ends in %s, sum of the digits = %d\n", name, n, digits[n-10:], sum)
	fmt.Fprintf(os.Stderr, "%s, %d digits: %.3f ms\n", name, n, ms)
}

func main() {
	report("One digit at a time", 1000, oneDigitAtATime)
	report("Nine digits at a time", 1000, nineDigitsAtATime)
	report("All at once", 1000, allAtOnce)
	report("All at once", 10000, allAtOnce)
}
