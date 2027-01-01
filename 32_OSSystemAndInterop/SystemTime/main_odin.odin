// Rosetta Code: System time - https://rosettacode.org/wiki/System_time
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// D43: the time goes to stderr; stdout gets one check line computed from the year read (verify ignores stderr).
// Changed (D102): every language prints the time as YYYY-MM-DD HH:MM:SS UTC.
package main

import "core:fmt"
import "core:time"

main :: proc() {
	now := time.now()
	year, month, day := time.date(now)
	hour, min, sec := time.clock(now)
	fmt.eprintfln("%d-%02d-%02d %02d:%02d:%02d UTC", year, int(month), day, hour, min, sec)
	fmt.printfln("System time read: year >= 2025: %v", year >= 2025)
}
