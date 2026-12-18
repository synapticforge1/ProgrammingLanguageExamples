// Rosetta Code: Write float arrays to a text file - https://rosettacode.org/wiki/Write_float_arrays_to_a_text_file
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to work in work_v/ (D82) and read back; the RC code printed %e, the task shows %g, and V's %g ignores the precision, so format_g builds it from %e and %f; removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
import strconv
import os
import time
import math

const x = [f64(1.0), 2, 3, 1e11]
const xp = 3
const yp = 5

// Windows can briefly hold a deleted file, so removal retries.
fn remove_work(work string) {
	for _ in 0 .. 50 {
		os.rmdir_all(work) or {}
		if !os.exists(work) {
			return
		}
		time.sleep(20 * time.millisecond)
	}
	panic('cannot remove ' + work)
}

fn strip(s string) string {
	if !s.contains('.') {
		return s
	}
	return s.trim_right('0').trim_right('.')
}

// C's %.{prec}g: prec significant digits, trailing zeros dropped, exponent form below 1e-4 or from 10^prec.
fn format_g(v f64, prec int) string {
	e_form := unsafe { strconv.v_sprintf('%.${prec - 1}e', v) }
	parts := e_form.split('e')
	exp := parts[1].int()
	if exp < -4 || exp >= prec {
		a := if exp < 0 { -exp } else { exp }
		return strip(parts[0]) + 'e' + (if exp < 0 { '-' } else { '+' }) + (if a < 10 { '0' } else { '' }) + a.str()
	}
	return strip(unsafe { strconv.v_sprintf('%.${prec - 1 - exp}f', v) })
}

fn main() {
	work := 'work_v'
	remove_work(work)
	os.mkdir_all(work) or { panic(err) }
	mut file := os.create(work + '/sqrt.dat')!
	for idx, _ in x {
		fsg := format_g(x[idx], xp) + '\t' + format_g(math.sqrt(x[idx]), yp)
		file.write_string('${fsg}\n')!
	}
	file.close()

	// check: read the file back and print it
	print(os.read_file(work + '/sqrt.dat')!)
	remove_work(work)
}
