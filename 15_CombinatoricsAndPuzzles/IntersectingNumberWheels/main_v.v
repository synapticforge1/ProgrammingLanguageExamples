// Rosetta Code: Intersecting number wheels - https://rosettacode.org/wiki/Intersecting_number_wheels
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn next_from(mut w map[string][]string, start string) string {
	mut name := start
	for {
		nxt := w[name][0]
		mut rotated := w[name][1..].clone()
		rotated << nxt
		w[name] = rotated
		if nxt[0] >= u8(`0`) && nxt[0] <= u8(`9`) {
			return nxt
		}
		name = nxt
	}
	return ''
}

fn main() {
	groups := [
		'A: 1 2 3',
		'A: 1 B 2; B: 3 4',
		'A: 1 D D; D: 6 7 8',
		'A: 1 B C; B: 3 4; C: 5 B',
	]
	for group in groups {
		println('Intersecting Number Wheel group:\n  ${group}')
		mut wheel := map[string][]string{}
		mut first := ''
		for w in group.split(';') {
			parts := w.trim_space().split(' ')
			name := parts[0].trim_right(':')
			wheel[name] = parts[1..].clone()
			if first == '' {
				first = name
			}
		}
		mut gen := []string{}
		for _ in 0 .. 20 {
			gen << next_from(mut wheel, first)
		}
		println('  Generates:\n    ${gen.join(' ')} ...\n')
	}
}
