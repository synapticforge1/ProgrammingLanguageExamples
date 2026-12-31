// Rosetta Code: Text processing/Max licenses in use - https://rosettacode.org/wiki/Text_processing/Max_licenses_in_use
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import os

fn main() {
	mut out := 0
	mut max_out := -1
	mut max_times := []string{}
	for job in os.read_lines('rsc/mlijobs.txt')! {
		out += if job.contains('OUT') { 1 } else { -1 }
		if out > max_out {
			max_out = out
			max_times = []string{}
		}
		if out == max_out {
			max_times << job.fields()[3]
		}
	}
	println('Maximum simultaneous license use is ${max_out} at the following times:')
	println('  ' + max_times.join('\n  '))
}
