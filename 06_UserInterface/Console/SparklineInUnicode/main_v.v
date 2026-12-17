// Rosetta Code: Sparkline in unicode - https://rosettacode.org/wiki/Sparkline_in_unicode
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data and binning. See ATTRIBUTION.md.
// Maps a series of numbers onto the eight block characters
// U+2581..U+2588 (▁▂▃▄▅▆▇█): level = floor((v - min) / (max - min) * 8),
// capped at 7, so the minimum is always ▁ and the maximum █.
// This binning reproduces the task's two edge cases:
//   0, 1, 19, 20                -> ▁▁██
//   0, 999, 4000, 4999, 7000, 7999 -> ▁▁▅▅██
// Input tokens may be separated by whitespace and/or commas.

fn sparkline(values []f64) string {
	levels := ['▁', '▂', '▃', '▄', '▅', '▆', '▇', '█']
	mut lo := values[0]
	mut hi := values[0]
	for v in values {
		if v < lo {
			lo = v
		}
		if v > hi {
			hi = v
		}
	}
	mut out := ''
	for v in values {
		mut idx := 0
		if hi > lo {
			idx = int((v - lo) / (hi - lo) * 8.0)
			if idx > 7 {
				idx = 7
			}
		}
		out += levels[idx]
	}
	return out
}

fn parse(input string) []f64 {
	clean := input.replace(',', ' ')
	mut values := []f64{}
	for tok in clean.split(' ') {
		t := tok.trim_space()
		if t != '' {
			values << t.f64()
		}
	}
	return values
}

fn show(input string) {
	values := parse(input)
	mut lo := values[0]
	mut hi := values[0]
	for v in values {
		if v < lo {
			lo = v
		}
		if v > hi {
			hi = v
		}
	}
	println('\nNumbers: ${input}')
	println('  min: ${lo:.6f}; max: ${hi:.6f}')
	println('  ${sparkline(values)}')
}

fn main() {
	show('0 0 1 1')
	show(' 0 1 19 20')
	show(' 0 999 4000 4999 7000 7999')
	show('1 2 3 4 5 6 7 8 7 6 5 4 3 2 1')
	show('1.5, 0.5 3.5, 2.5 5.5, 4.5 7.5, 6.5 ')
}
