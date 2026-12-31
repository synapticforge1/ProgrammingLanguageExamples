// Rosetta Code: Calmo numbers - https://rosettacode.org/wiki/Calmo_numbers
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:slice"
import "core:strings"

LIMIT :: 1000

is_prime :: proc(n: int) -> bool {
	if n < 2 {
		return false
	}
	if n % 2 == 0 {
		return n == 2
	}
	if n % 3 == 0 {
		return n == 3
	}
	d := 5
	for d * d <= n {
		if n % d == 0 {
			return false
		}
		d += 2
		if n % d == 0 {
			return false
		}
		d += 4
	}
	return true
}

eligible_divisors :: proc(n: int) -> [dynamic]int {
	divs: [dynamic]int
	if n < 1 {
		return divs
	}
	k := 2 if n % 2 != 0 else 1
	for i := k + 1; i * i <= n; i += k {
		if n % i == 0 {
			append(&divs, i)
			j := n / i
			if j != i {
				append(&divs, j)
			}
		}
	}
	if len(divs) > 1 {
		slice.sort(divs[:])
	}
	return divs
}

join :: proc(values: []int) -> string {
	sb := strings.builder_make()
	for v, i in values {
		if i > 0 {
			strings.write_string(&sb, ", ")
		}
		strings.write_int(&sb, v)
	}
	return strings.to_string(sb)
}

main :: proc() {
	fmt.println("Calmo numbers under 1,000:")
	fmt.println("Number  Eligible divisors           Partial sums")
	fmt.println("------------------------------------------------")
	for i in 2 ..< LIMIT {
		ed := eligible_divisors(i)
		defer delete(ed)
		edc := len(ed)
		if edc == 0 || edc % 3 != 0 {
			continue
		}
		is_calmo := true
		ps: [dynamic]int
		defer delete(ps)
		for j := 0; j < edc; j += 3 {
			sum := ed[j] + ed[j + 1] + ed[j + 2]
			if !is_prime(sum) {
				is_calmo = false
				break
			}
			append(&ps, sum)
		}
		if is_calmo {
			fmt.printf("%3d     [%s]  \t[%s]\n", i, join(ed[:]), join(ps[:]))
		}
	}
}
