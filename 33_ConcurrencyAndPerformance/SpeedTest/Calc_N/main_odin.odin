// Original benchmark from this collection (not a Rosetta Code task): Calc_N
// Transliterated from main_c.c.
package main

import "core:fmt"
import "core:os"
import "core:sync"
import "core:thread"
import "core:time"

partial :: proc(n, a1: i64) -> i64 {
	acc: i64 = 0
	r1 := n - a1
	for a2 := a1; a2 <= r1 / 7; a2 += 1 {
		r2 := r1 - a2
		x2 := a1 ~ a2
		for a3 := a2; a3 <= r2 / 6; a3 += 1 {
			r3 := r2 - a3
			x3 := x2 ~ a3
			for a4 := a3; a4 <= r3 / 5; a4 += 1 {
				r4 := r3 - a4
				x4 := x3 ~ a4
				for a5 := a4; a5 <= r4 / 4; a5 += 1 {
					r5 := r4 - a5
					x5 := x4 ~ a5
					for a6 := a5; a6 <= r5 / 3; a6 += 1 {
						r6 := r5 - a6
						x6 := x5 ~ a6
						for a7 := a6; a7 <= r6 / 2; a7 += 1 {
							a8 := r6 - a7
							acc += x6 ~ a7 ~ a8
						}
					}
				}
			}
		}
	}
	return acc
}

Job :: struct {
	n, max_a1: i64,
}

next_a1: i64
total_ans: i64

run :: proc(t: ^thread.Thread) {
	job := cast(^Job)t.data
	sum: i64 = 0
	for {
		a1 := sync.atomic_add(&next_a1, 1)
		if a1 > job.max_a1 {
			break
		}
		sum += partial(job.n, a1)
	}
	sync.atomic_add(&total_ans, sum)
}

calc_n :: proc(n: i64) {
	t1 := time.now()
	job := Job{n, n / 8}
	sync.atomic_store(&next_a1, 1)
	sync.atomic_store(&total_ans, 0)
	nt := max(1, min(os.get_processor_core_count(), 256))
	threads: [256]^thread.Thread
	for i in 0 ..< nt {
		threads[i] = thread.create(run)
		threads[i].data = &job
		thread.start(threads[i])
	}
	for i in 0 ..< nt {
		thread.join(threads[i])
		thread.destroy(threads[i])
	}
	fmt.printfln("n = %d, ans = %d", n, sync.atomic_load(&total_ans))
	fmt.eprintfln("n = %d, cost = %fs", n, time.duration_seconds(time.since(t1)))
}

main :: proc() {
	test_values := [?]i64{100, 160, 300, 400, 500, 600}
	for n in test_values {
		calc_n(n)
	}
}
