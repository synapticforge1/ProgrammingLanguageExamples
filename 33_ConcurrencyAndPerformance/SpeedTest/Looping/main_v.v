// Original benchmark from this collection (not a Rosetta Code task): Looping
// Transliterated from main_py.py.
// Note: `v` builds without optimization unless told to; build a speed test with `v -prod`.
import strings
import time

fn runner() string {
	// strings.Builder avoids repeated concatenation.
	mut sb := strings.new_builder(8_000_000)
	for i in 1 .. 1_000_001 {
		sb.write_decimal(i)
		sb.write_u8(` `)
	}
	return sb.str()
}

fn main() {
	watch := time.new_stopwatch()
	output := runner()
	elapsed := watch.elapsed()

	// The string itself is not printed (about 6.9 MB); a summary read back from it is.
	mut count := 0
	for c in output {
		if c == ` ` {
			count++
		}
	}
	body := output[..output.len - 1]
	last := body.last_index(' ') or { -1 } + 1
	println('Built a string of ${count} numbers: ${output.len} characters')
	println('Last number: ${body[last..]}')

	eprintln('${f64(elapsed.nanoseconds()) / 1000000.0} milli-s')
}
