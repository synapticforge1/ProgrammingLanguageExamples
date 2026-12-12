// Rosetta Code: Parallel calculations - https://rosettacode.org/wiki/Parallel_calculations
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// One core:thread per number; each thread writes only its own slot of lowest.
package main

import "core:fmt"
import "core:math"
import "core:thread"

COUNT :: 6

numbers := [COUNT]u64{112272537195293, 112582718962171, 112272537095293, 115280098190773, 115797840077099, 1099726829285419}
lowest: [COUNT]u64

lowest_factor :: proc(n, start: u64) -> u64 {
	if n % 2 == 0 {
		return 2
	}
	search_max := u64(math.sqrt(f64(n))) + 1
	for i := start; i < search_max; i += 2 {
		if n % i == 0 {
			return i
		}
	}
	return n
}

worker :: proc(t: ^thread.Thread) {
	lowest[t.user_index] = lowest_factor(numbers[t.user_index], 3)
}

main :: proc() {
	threads: [COUNT]^thread.Thread
	for i in 0 ..< COUNT {
		threads[i] = thread.create(worker)
		threads[i].user_index = i
		thread.start(threads[i])
	}
	for t in threads {
		thread.join(t)
		thread.destroy(t)
	}

	fmt.println("For these numbers:")
	for n in numbers {
		fmt.println(n)
	}

	best := 0
	for i in 1 ..< COUNT {
		if lowest[i] > lowest[best] || (lowest[i] == lowest[best] && numbers[i] > numbers[best]) {
			best = i
		}
	}

	n, low := numbers[best], lowest[best]
	fmt.printfln("The one with the largest minimum prime factor is %d:", numbers[best])
	fmt.print("All its prime factors in order are: [")
	first := true
	for n > 1 {
		if !first {
			fmt.print(", ")
		}
		first = false
		fmt.print(low)
		n /= low
		low = lowest_factor(n, max(low, 3))
	}
	fmt.println("]")
}
