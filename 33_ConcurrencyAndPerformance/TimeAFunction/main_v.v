// Rosetta Code: Time a function - https://rosettacode.org/wiki/Time_a_function
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import math
import time

const reps = 10000

fn nothing() {}

fn identity(x int) int {
	return x
}

fn qsort(l []int) []int {
	if l.len <= 1 {
		return l
	}
	mut lt := []int{}
	mut ge := []int{}
	for y in l[1..] {
		if y < l[0] {
			lt << y
		} else {
			ge << y
		}
	}
	mut out := qsort(lt)
	out << l[0]
	out << qsort(ge)
	return out
}

fn range_n(n int) []int {
	mut v := []int{}
	for i in 0 .. n {
		v << i
	}
	return v
}

fn show(v []int) string {
	return '[' + v.map(it.str()).join(', ') + ']'
}

// microseconds per call of f, measured with the monotonic clock
fn usec(f fn () i64) f64 {
	mut sink := i64(0)
	start := time.sys_mono_now()
	for _ in 0 .. reps {
		sink += f()
	}
	elapsed := time.sys_mono_now() - start
	if sink == -1 {
		println(sink)
	}
	return f64(elapsed) / 1000.0 / reps
}

fn report(label string, f fn () i64) {
	eprintln('${label} takes ${usec(f):.4} microseconds per call')
}

fn main() {
	println('nothing() -> none')
	report('nothing()', fn () i64 {
		nothing()
		return 0
	})
	println('identity(1) -> ${identity(1)}')
	report('identity(1)', fn () i64 {
		return i64(identity(1))
	})
	println('pow(2, 30) -> ${i64(math.pow(2.0, 30.0))}')
	report('pow(2, 30)', fn () i64 {
		return i64(math.pow(2.0, 30.0))
	})
	for n in 0 .. 10 {
		println('qsort(range(${n})) -> ${show(qsort(range_n(n)))}')
		report('qsort(range(${n}))', fn [n] () i64 {
			return i64(qsort(range_n(n)).len)
		})
	}
}
