// Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
// Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Three ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
// The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
// tries each combination of digits once. The results go to stdout, the times to stderr.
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

func report(name string, search func(int) []uint64, maxLen int) {
	start := time.Now()
	found := search(maxLen)
	ms := time.Since(start).Seconds() * 1000
	texts := make([]string, len(found))
	for i, n := range found {
		texts[i] = strconv.FormatUint(n, 10)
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
}
