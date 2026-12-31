// Rosetta Code: Suffixation of decimal numbers - https://rosettacode.org/wiki/Suffixation_of_decimal_numbers
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:math"
import "core:strconv"
import "core:strings"

SUFFIXES := [14]string{"", "K", "M", "G", "T", "P", "E", "Z", "Y", "X", "W", "V", "U", "googol"}

// digits < 0: not given
suffize :: proc(input: string, digits: int, base: int) -> string {
	exponent_distance := 10 if base == 2 else 3
	sb: strings.Builder
	strings.builder_init(&sb, context.temp_allocator)
	for c in input {
		if c != ',' && c != ' ' {
			strings.write_rune(&sb, c)
		}
	}
	num := strings.to_string(sb)
	sign := ""
	if num[0] == '+' || num[0] == '-' {
		sign = num[:1]
		num = num[1:]
	}
	value, _ := strconv.parse_f64(num)
	value = abs(value)

	suffix_index := 0
	if base == 10 && value >= 1e100 {
		suffix_index = 13
		value /= 1e100
	} else if value > 1 {
		magnitude := math.floor(math.ln(value) / math.ln(f64(base)))
		suffix_index = min(int(math.floor(magnitude / f64(exponent_distance))), 12)
		value /= math.pow(f64(base), f64(exponent_distance * suffix_index))
	}

	num_str: string
	if digits >= 0 {
		num_str = fmt.tprintf("%.*f", digits, value)
	} else {
		num_str = fmt.tprintf("%.3f", value)
		num_str = strings.trim_right(num_str, "0")
		num_str = strings.trim_right(num_str, ".")
	}
	return fmt.tprintf("%s%s%s%s", sign, num_str, SUFFIXES[suffix_index], "i" if base == 2 else "")
}

Test :: struct {
	num:    string,
	digits: int, // -1: not given
	base:   int, // 0: not given
}

main :: proc() {
	tests := [?]Test{
		{"87,654,321", -1, 0},
		{"-998,877,665,544,332,211,000", 3, 0},
		{"+112,233", 0, 0},
		{"16,777,216", 1, 0},
		{"456,789,100,000,000", 2, 0},
		{"456,789,100,000,000", 2, 10},
		{"456,789,100,000,000", 5, 2},
		{"456,789,100,000.000e+00", 0, 10},
		{"+16777216", -1, 2},
		{"1.2e101", -1, 0},
	}
	for t in tests {
		label := t.num
		if t.digits >= 0 || t.base != 0 {
			if t.digits >= 0 {
				label = fmt.tprintf("%s %d", label, t.digits)
			} else {
				label = fmt.tprintf("%s None", label)
			}
		}
		if t.base != 0 {
			label = fmt.tprintf("%s %d", label, t.base)
		}
		fmt.printfln("%s : %s", label, suffize(t.num, t.digits, 10 if t.base == 0 else t.base))
	}
}
