// Rosetta Code: Word wheel - https://rosettacode.org/wiki/Word_wheel
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import os

fn get_counts(s string) map[rune]int {
	mut counts := map[rune]int{}
	for c in s.runes() {
		counts[c] = counts[c] + 1
	}
	return counts
}

fn main() {
	chars := 'NDEOKGELW'.to_lower()
	grid_count := get_counts(chars)
	mid := chars[4]

	content := os.read_file('rsc/unixdict.txt') or {
		println('Error: could not read rsc/unixdict.txt')
		return
	}
	mut found := []string{}
	for w in content.to_lower().fields() {
		if w.len < 3 || w.len > 9 {
			continue
		}
		if !w.contains_u8(mid) {
			continue
		}
		mut ok := true
		for c, n in get_counts(w) {
			if grid_count[c] < n {
				ok = false
				break
			}
		}
		if ok {
			found << w
		}
	}
	println('Found ${found.len} words:')
	for w in found {
		println(w)
	}
}
