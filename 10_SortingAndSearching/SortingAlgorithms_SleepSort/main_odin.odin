// Rosetta Code: Sorting algorithms/Sleep sort - https://rosettacode.org/wiki/Sorting_algorithms/Sleep_sort
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:sync"
import "core:thread"
import "core:time"

Job :: struct {
	n:    int,
	lock: ^sync.Mutex,
}

// One thread per value: sleep value*50 ms, then print the value.
worker :: proc(t: ^thread.Thread) {
	job := cast(^Job)t.data
	time.sleep(time.Duration(job.n) * 50 * time.Millisecond)
	sync.mutex_lock(job.lock)
	fmt.printf("%d ", job.n)
	sync.mutex_unlock(job.lock)
}

main :: proc() {
	values := [8]int{3, 1, 4, 1, 5, 9, 2, 6}
	for v, i in values {
		fmt.printf("%d%s", v, i == len(values) - 1 ? "\n" : " ")
	}

	lock: sync.Mutex
	jobs: [8]Job
	threads: [8]^thread.Thread
	for v, i in values {
		jobs[i] = Job{v, &lock}
		threads[i] = thread.create(worker)
		threads[i].data = &jobs[i]
		thread.start(threads[i])
	}
	for t in threads {
		thread.join(t)
		thread.destroy(t)
	}
	fmt.println()
}
