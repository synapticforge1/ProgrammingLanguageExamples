// Rosetta Code: Validate International Securities Identification Number - https://rosettacode.org/wiki/Validate_International_Securities_Identification_Number
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

check_isin :: proc(a: string) -> bool {
	s: [24]int
	j := 0
	if len(a) != 12 do return false
	for i in 0 ..< 12 {
		k := int(a[i])
		if k >= '0' && k <= '9' {
			if i < 2 do return false
			s[j] = k - '0'
			j += 1
		} else if k >= 'A' && k <= 'Z' {
			if i == 11 do return false
			k -= 'A' - 10
			s[j] = k / 10
			s[j + 1] = k % 10
			j += 2
		} else {
			return false
		}
	}

	v := 0
	for i := j - 2; i >= 0; i -= 2 {
		k := 2 * s[i]
		v += k > 9 ? k - 9 : k
	}
	for i := j - 1; i >= 0; i -= 2 {
		v += s[i]
	}
	return v % 10 == 0
}

main :: proc() {
	test := [7]string{"US0378331005", "US0373831005", "U50378331005", "US03378331005", "AU0000XVGZA3", "AU0000VXGZA3", "FR0000988040"}
	fmt.print("[")
	for t, i in test {
		fmt.print(check_isin(t) ? "True" : "False")
		fmt.print(i == 6 ? "]\n" : ", ")
	}
}
