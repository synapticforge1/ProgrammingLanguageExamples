// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Four ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
// The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
// tries each combination of digits once. The fourth also drops the combinations that cannot fit any more, and finds all 89
// narcissistic numbers. 60 digits are enough: 61 nines give a sum of only 60 digits, so no longer number can be narcissistic.
// The results go to stdout, the times to stderr.
package main

import (
	"fmt"
	"os"
	"slices"
	"strconv"
	"strings"
	"time"
)

// The standard library has no integer power; math.Pow works with floating-point numbers.
func intPow(base uint64, exponent int) uint64 {
	result := uint64(1)
	for range exponent {
		result *= base
	}
	return result
}

func powers(exponent int) (power [10]uint64) {
	for d := range power {
		power[d] = intPow(uint64(d), exponent)
	}
	return power
}

// The numbers with this many digits are low <= n < high; 0 counts as a number with one digit.
func limits(length int) (low, high uint64) {
	if length > 1 {
		low = intPow(10, length-1)
	}
	return low, intPow(10, length)
}

// Tests every number; takes the digits off with division and looks their powers up in a table.
func byDivision(maxLen int) (found []uint64) {
	for length := 1; length <= maxLen; length++ {
		power := powers(length)
		low, high := limits(length)
		for n := low; n < high; n++ {
			total := uint64(0)
			for rest := n; rest > 0; rest /= 10 {
				total += power[rest%10]
			}
			if total == n {
				found = append(found, n)
			}
		}
	}
	return found
}

// Tests every number; reads the digits from its text and computes each power again.
func byText(maxLen int) (found []uint64) {
	for n := range intPow(10, maxLen) {
		text := strconv.FormatUint(n, 10)
		total := uint64(0)
		for _, c := range []byte(text) {
			total += intPow(uint64(c-'0'), len(text))
		}
		if total == n {
			found = append(found, n)
		}
	}
	return found
}

// The third method does not count digits in an array, as the Python version does, but in one 64-bit tally: four bits for
// each digit from 1 to 9 (enough for 15 places). Two combinations are then compared with one ==, and a table with the
// tallies of 0 to 999 handles three digits of a sum at a time. Zeros are not counted: the length of the sum settles them.
func tallyDigit(digit int) uint64 {
	if digit == 0 {
		return 0
	}
	return 1 << (4 * digit)
}

type search struct {
	power     [10]uint64 // the power of each digit
	tally     [10]uint64 // the tally of each digit
	tallyOf   [1000]uint64
	low, high uint64
	found     []uint64
}

// Adds `places` more digits, none larger than `digit`. The last place has its own loop, without a call for each combination.
func (s *search) extend(places, digit int, total, tally uint64) {
	if places > 1 {
		for d := digit; d >= 0; d-- {
			s.extend(places-1, d, total+s.power[d], tally+s.tally[d])
		}
		return
	}
	for d := digit; d >= 0; d-- {
		sum := total + s.power[d]
		if sum < s.low || sum >= s.high {
			continue
		}
		// A sum is narcissistic when its own digits are the combination that made it.
		own := uint64(0)
		for rest := sum; rest > 0; rest /= 1000 {
			own += s.tallyOf[rest%1000]
		}
		if own == tally+s.tally[d] {
			s.found = append(s.found, sum)
		}
	}
}

// Tries each combination of digits once.
func byCombinations(maxLen int) []uint64 {
	var s search
	for d := range s.tally {
		s.tally[d] = tallyDigit(d)
	}
	for n := range s.tallyOf {
		s.tallyOf[n] = tallyDigit(n/100) + tallyDigit(n/10%10) + tallyDigit(n%10)
	}
	for length := 1; length <= maxLen; length++ {
		s.power = powers(length)
		s.low, s.high = limits(length)
		s.extend(length, 9, 0, 0)
	}
	slices.Sort(s.found)
	return s.found
}

// Chooses how often each digit occurs, the nines first. The digits that are left can add between nothing and `places` times the
// next digit's power, so the sum lies between two limits. Where the limits start with the same digits, the sum starts with them
// too, and those digits must fit the combination. That drops nearly all of the combinations early.
// A sum has up to 60 digits, too many for 64 bits, so it is kept in four parts of 15 digits, the highest part first.
const (
	parts      = 4
	partDigits = 15
	maxDigits  = parts * partDigits
	partLimit  = 1_000_000_000_000_000
)

type sum [parts]uint64

// Returns s + times * power.
func (s sum) plus(power *sum, times int) sum {
	carry := uint64(0)
	for i := parts - 1; i >= 0; i-- {
		value := s[i] + power[i]*uint64(times) + carry
		carry = value / partLimit
		s[i] = value % partLimit
	}
	return s
}

type fitting struct {
	unit   [partDigits]uint64 // what one of each digit in a part is worth: 10^14 to 1
	power  [10]sum
	count  [10]int8
	length int
	found  []string // with zeros in front, so that sorting texts sorts numbers
}

func (f *fitting) digitAt(s *sum, place int) int {
	return int(s[place/partDigits] / f.unit[place%partDigits] % 10)
}

// Fills `places` more places with the digits from `digit` down to 0. The first `fixed` digits of the sum are known; `seen` says
// how often each digit is among them, and `small` how many of them are `digit` or less.
func (f *fitting) fill(digit, places int, total sum, fixed int, seen [10]int8, small int) {
	top := total.plus(&f.power[digit], places)
	first := maxDigits - f.length // the place of the first digit; those before it must stay 0
	for ; fixed < maxDigits; fixed++ {
		d := f.digitAt(&total, fixed)
		if d != f.digitAt(&top, fixed) {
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
		} else if small++; small > places {
			return
		}
	}
	if fixed == maxDigits { // the limits are equal, and every digit fits
		text := make([]byte, maxDigits)
		for i := range text {
			text[i] = byte('0' + f.digitAt(&total, i))
		}
		f.found = append(f.found, string(text))
		return
	}
	least := int(seen[digit])
	small -= least
	for times := least; times <= places-small; times++ {
		f.count[digit] = int8(times)
		f.fill(digit-1, places-times, total.plus(&f.power[digit], times), fixed, seen, small)
	}
}

func byFitting(maxLen int) []string {
	var f fitting
	for i := range f.unit {
		f.unit[i] = intPow(10, partDigits-1-i)
	}
	for d := range f.power {
		f.power[d][parts-1] = 1
	}
	for f.length = 1; f.length <= maxLen; f.length++ {
		for d := range f.power {
			f.power[d] = sum{}.plus(&f.power[d], d)
		}
		f.fill(9, f.length, sum{}, 0, [10]int8{}, 0)
	}
	slices.Sort(f.found)
	for i, text := range f.found {
		f.found[i] = strings.TrimLeft(text[:maxDigits-1], "0") + text[maxDigits-1:]
	}
	return f.found
}

func report[T uint64 | string](name string, search func(int) []T, maxLen int) {
	start := time.Now()
	found := search(maxLen)
	ms := time.Since(start).Seconds() * 1000
	texts := make([]string, len(found))
	for i, n := range found {
		texts[i] = fmt.Sprint(n)
	}
	fmt.Printf("%s, up to %d digits: %d found\n", name, maxLen, len(found))
	fmt.Println(strings.Join(texts, " "))
	fmt.Fprintf(os.Stderr, "%s, up to %d digits: %.3f ms\n", name, maxLen, ms)
}

func main() {
	report("Every number, by division", byDivision, 6)
	report("Every number, by text", byText, 6)
	report("Each combination of digits", byCombinations, 6)
	report("Each combination of digits", byCombinations, 15)
	report("Combinations that still fit", byFitting, 15)
	report("Combinations that still fit", byFitting, 60)
}
