// Rosetta Code: Convert seconds to compound duration - https://rosettacode.org/wiki/Convert_seconds_to_compound_duration
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

time_str :: proc(sec_in: int) -> string {
	sec := sec_in
	wks := sec / 604800
	sec %= 604800
	ds := sec / 86400
	sec %= 86400
	hrs := sec / 3600
	sec %= 3600
	mins := sec / 60
	sec %= 60
	res := strings.builder_make()
	comma_required := false
	if wks != 0 {
		fmt.sbprintf(&res, "%d wk", wks)
		comma_required = true
	}
	if ds != 0 {
		if comma_required {
			strings.write_string(&res, ", ")
		}
		fmt.sbprintf(&res, "%d d", ds)
		comma_required = true
	}
	if hrs != 0 {
		if comma_required {
			strings.write_string(&res, ", ")
		}
		fmt.sbprintf(&res, "%d hr", hrs)
		comma_required = true
	}
	if mins != 0 {
		if comma_required {
			strings.write_string(&res, ", ")
		}
		fmt.sbprintf(&res, "%d min", mins)
		comma_required = true
	}
	if sec != 0 {
		if comma_required {
			strings.write_string(&res, ", ")
		}
		fmt.sbprintf(&res, "%d sec", sec)
	}
	return strings.to_string(res)
}

main :: proc() {
	for s in ([3]int{7259, 86400, 6000000}) {
		fmt.printfln("%7d sec = %s", s, time_str(s))
	}
}
