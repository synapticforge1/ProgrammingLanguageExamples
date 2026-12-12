// Rosetta Code: Time a function - https://rosettacode.org/wiki/Time_a_function
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:math"
import "core:os"
import "core:strings"
import "core:time"

REPS :: 10000

sink: int

nothing :: proc() {}

identity :: proc(x: int) -> int { return x }

qsort :: proc(l: []int) -> []int {
	if len(l) <= 1 {
		return l
	}
	lt, ge: [dynamic]int
	for y in l[1:] {
		if y < l[0] {
			append(&lt, y)
		} else {
			append(&ge, y)
		}
	}
	out: [dynamic]int
	append(&out, ..qsort(lt[:]))
	append(&out, l[0])
	append(&out, ..qsort(ge[:]))
	return out[:]
}

range_n :: proc(n: int) -> []int {
	v := make([]int, n)
	for i in 0 ..< n {
		v[i] = i
	}
	return v
}

show :: proc(v: []int) -> string {
	sb: strings.Builder
	strings.write_string(&sb, "[")
	for x, i in v {
		if i > 0 {
			strings.write_string(&sb, ", ")
		}
		fmt.sbprint(&sb, x)
	}
	strings.write_string(&sb, "]")
	return strings.to_string(sb)
}

// microseconds per call of f
usec :: proc(f: proc(int), arg: int) -> f64 {
	t0 := time.now()
	for _ in 0 ..< REPS {
		f(arg)
	}
	return f64(time.duration_nanoseconds(time.since(t0))) / 1000 / REPS
}

report :: proc(label: string, f: proc(int), arg: int) {
	fmt.eprintfln("%s takes %.4f microseconds per call", label, usec(f, arg))
}

act_nothing :: proc(arg: int) { nothing() }
act_identity :: proc(arg: int) { sink += identity(arg) }
act_pow :: proc(arg: int) { sink += int(math.pow(2.0, f64(arg))) }
act_qsort :: proc(n: int) { sink += len(qsort(range_n(n))) }

main :: proc() {
	fmt.println("nothing() -> none")
	report("nothing()", act_nothing, 0)
	fmt.println("identity(1) ->", identity(1))
	report("identity(1)", act_identity, 1)
	fmt.println("pow(2, 30) ->", int(math.pow(2.0, 30.0)))
	report("pow(2, 30)", act_pow, 30)
	for n in 0 ..< 10 {
		fmt.printfln("qsort(range(%d)) -> %s", n, show(qsort(range_n(n))))
		report(fmt.tprintf("qsort(range(%d))", n), act_qsort, n)
	}
}
