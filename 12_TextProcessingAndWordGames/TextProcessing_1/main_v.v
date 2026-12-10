// Rosetta Code: Text processing/1 - https://rosettacode.org/wiki/Text_processing/1
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import math
import os

fn main() {
	text := os.read_file('rsc/readings.txt') or {
		eprintln("Can't open rsc/readings.txt")
		exit(1)
	}
	mut grand_total := 0.0
	mut readings := 0
	mut date := ''
	mut run := 0
	mut max_run := -1
	mut finish_line := ''

	for raw in text.split('\n') {
		fields := raw.fields()
		if fields.len == 0 {
			continue
		}
		date = fields[0]
		if fields.len == 49 {
			mut accept := 0
			mut total := 0.0
			for i := 1; i < fields.len; i += 2 {
				if fields[i + 1].int() >= 1 {
					accept++
					total += fields[i].f64()
					if run > max_run {
						max_run = run
						finish_line = date
					}
					run = 0
				} else {
					run++
				}
			}
			grand_total += total
			readings += accept
			avg := if accept > 0 { total / f64(accept) } else { 0.0 }
			println('Line:  ${date}  Reject: ${24 - accept:2}  Accept: ${accept:2}  Line_tot: ${f3(total):7}  Line_avg: ${f3(avg):7}')
		} else {
			println('Line:  ${date} does not have 49 fields and has been ignored')
		}
	}

	if run > max_run {
		max_run = run
		finish_line = date
	}

	average := if readings > 0 { grand_total / f64(readings) } else { 0.0 }
	println('\nFile     = readings.txt')
	println('Total    = ${f3(grand_total):7}')
	println('Readings = ${readings}')
	println('Average  = ${f3(average):-7}')
	println('\nMaximum run of ${max_run} consecutive false readings')
	println('ends at line starting with date: ${finish_line}')
}

// x (>= 0, below 2^52) rounded to 3 decimals exactly from its binary value, ties to even (like C and Python;
// V's own float formatting rounds the shortest decimal form instead).
fn f3(x f64) string {
	bits := math.f64_bits(x)
	ex := int((bits >> 52) & 0x7ff)
	mut mant := bits & ((u64(1) << 52) - 1)
	if ex != 0 {
		mant |= u64(1) << 52
	}
	e := (if ex == 0 { 1 } else { ex }) - 1075
	n := mant * 1000
	s := u64(-e)
	mut q := u64(0)
	if s < 64 {
		q = n >> s
		r := n - (q << s)
		half := u64(1) << (s - 1)
		if r > half || (r == half && q % 2 == 1) {
			q++
		}
	}
	frac := q % 1000
	fs := if frac < 10 { '00${frac}' } else if frac < 100 { '0${frac}' } else { '${frac}' }
	return '${q / 1000}.${fs}'
}
