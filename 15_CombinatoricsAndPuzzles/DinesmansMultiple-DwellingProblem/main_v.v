// Rosetta Code: Dinesman's multiple-dwelling problem - https://rosettacode.org/wiki/Dinesman's_multiple-dwelling_problem
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import math

const names = ['Baker', 'Cooper', 'Fletcher', 'Miller', 'Smith']

fn ok(p []int) bool {
	b, c, f, m, s := p[0], p[1], p[2], p[3], p[4]
	return b != 5 && c != 1 && f != 1 && f != 5 && c < m && math.abs(s - f) > 1 && math.abs(c - f) > 1
}

// Tries every unused floor for position k onwards; true at the first arrangement that satisfies ok().
fn search(mut p []int, mut used []bool, k int) bool {
	if k == 5 {
		return ok(p)
	}
	for floor in 1 .. 6 {
		if used[floor] {
			continue
		}
		used[floor] = true
		p[k] = floor
		if search(mut p, mut used, k + 1) {
			return true
		}
		used[floor] = false
	}
	return false
}

fn main() {
	mut p := []int{len: 5}
	mut used := []bool{len: 6}
	if search(mut p, mut used, 0) {
		for i, name in names {
			println('${name} ${p[i]}')
		}
	} else {
		println('No solution found.')
	}
}
