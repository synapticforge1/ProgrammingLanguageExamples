// Rosetta Code: Sparkline in unicode - https://rosettacode.org/wiki/Sparkline_in_unicode
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strconv"
import "core:strings"

bars := [8]string{"▁", "▂", "▃", "▄", "▅", "▆", "▇", "█"}

is_sep :: proc(r: rune) -> bool {
	return r == ' ' || r == ','
}

sparkline :: proc(line: string) {
	fields := strings.fields_proc(line, is_sep)
	nums := make([]f64, len(fields))
	for f, i in fields {
		nums[i], _ = strconv.parse_f64(f)
	}
	mn := nums[0]
	mx := nums[0]
	for v in nums {
		mn = min(mn, v)
		mx = max(mx, v)
	}
	fmt.printf("\nNumbers: %s\n", line)
	fmt.printf("  min: %.6f; max: %.6f\n", mn, mx)
	fmt.print("  ")
	for v in nums {
		k := int((v - mn) / (mx - mn) * 8)
		if k > 7 {
			k = 7
		}
		fmt.print(bars[k])
	}
	fmt.println()
}

main :: proc() {
	sparkline("0 0 1 1")
	sparkline(" 0 1 19 20")
	sparkline(" 0 999 4000 4999 7000 7999")
	sparkline("1 2 3 4 5 6 7 8 7 6 5 4 3 2 1")
	sparkline("1.5, 0.5 3.5, 2.5 5.5, 4.5 7.5, 6.5 ")
}
