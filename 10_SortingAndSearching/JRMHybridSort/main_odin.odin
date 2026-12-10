// Original benchmark from this collection (not a Rosetta Code task): JRMHybridSort
// Transliterated from main_go.go.
// The "NumPy engine" is replaced by: structure scan + hand-written base-256 LSD radix sort
// (dense non-negative range) or slice.sort (pattern-defeating quicksort) otherwise.
package main

import "core:fmt"
import "core:os"
import "core:slice"
import "core:time"

builtin_sort :: proc(a: []i32) {
	slice.sort(a)
}

radix_sort :: proc(a: []i32, mx: i32) {
	n := len(a)
	tmp := make([]i32, n)
	defer delete(tmp)
	src, dst := a, tmp
	for shift: u32 = 0; shift < 32 && (mx >> shift) > 0; shift += 8 {
		cnt: [257]int
		for i in 0 ..< n {
			cnt[((src[i] >> shift) & 255) + 1] += 1
		}
		for i in 0 ..< 256 {
			cnt[i + 1] += cnt[i]
		}
		for i in 0 ..< n {
			k := (src[i] >> shift) & 255
			dst[cnt[k]] = src[i]
			cnt[k] += 1
		}
		src, dst = dst, src
	}
	if raw_data(src) != raw_data(a) {
		copy(a, src)
	}
}

engine_sort :: proc(a: []i32) {
	n := len(a)
	is_sorted, is_rev := true, true
	mn, mx := a[0], a[0]
	for i in 1 ..< n {
		if a[i] < a[i - 1] {
			is_sorted = false
		}
		if a[i] > a[i - 1] {
			is_rev = false
		}
		mn = min(mn, a[i])
		mx = max(mx, a[i])
	}
	if is_sorted {
		return
	}
	if is_rev {
		slice.reverse(a)
		return
	}
	if i64(mx) - i64(mn) < i64(n) * 5 && mn >= 0 {
		radix_sort(a, mx)
	} else {
		builtin_sort(a)
	}
}

hybrid_sort :: proc(a: []i32) {
	n := len(a)
	if n < 10000 {
		builtin_sort(a)
		return
	}
	f, m, l := a[0], a[n / 2], a[n - 1]
	structured := (f <= m && m <= l) || (f >= m && m >= l)
	if structured {
		builtin_sort(a)
	} else {
		engine_sort(a)
	}
}

// Park-Miller "minstd": state starts at 1 for each size.
seed: u64

minstd :: proc() -> u32 {
	seed = seed * 48271 % 2147483647
	return u32(seed)
}

make_data :: proc(scene, size: int) -> []i32 {
	d := make([]i32, size)
	seed = 1
	for i in 0 ..< size {
		switch scene {
		case 0:
			d[i] = 1
		case 1:
			d[i] = i32(i)
		case 2:
			d[i] = i32(minstd() % u32(size + 1))
		case:
			d[i] = i32(size - i)
		}
	}
	return d
}

main :: proc() {
	sizes := [4]int{1000, 10000, 100000, 1000000}
	scenes := [4]string{"ones", "ascending", "random", "descending"}
	names := [3]string{"slice_sort_builtin", "RADIX_ENGINE", "ODIN_HYBRID"}
	fmt.eprintf("%-20s", "Algorithm")
	for s in sizes {
		fmt.eprintf(" %-10d", s)
	}
	fmt.eprintln()
	for scene, sc in scenes {
		fmt.eprintf("\n--- Data: %s ---\n", scene)
		first: [4][]i32 // the first algorithm's result for each size
		agree := [4]bool{true, true, true, true} // every result so far sorted and equal to the first
		for name, al in names {
			fmt.eprintf("%-20s", name)
			for n, si in sizes {
				d := make_data(sc, n)
				sum: i64
				for v in d {
					sum += i64(v)
				}
				t0 := time.now()
				switch al {
				case 0:
					builtin_sort(d)
				case 1:
					engine_sort(d)
				case:
					hybrid_sort(d)
				}
				el := time.duration_seconds(time.since(t0))
				sum2: i64
				for v, i in d {
					sum2 += i64(v)
					if i > 0 && v < d[i - 1] {
						agree[si] = false
					}
				}
				if sum != sum2 {
					agree[si] = false
				}
				if al == 0 {
					first[si] = d
				} else {
					if !slice.equal(d, first[si]) {
						agree[si] = false
					}
					delete(d)
				}
				fmt.eprintf("%-11.4f", el)
			}
			fmt.eprintln()
		}
		for n, si in sizes {
			if !agree[si] {
				fmt.printfln("MISMATCH in %s %d", scene, n)
				os.exit(1)
			}
			sum: i64
			for v in first[si] {
				sum += i64(v)
			}
			fmt.printfln("%-10s %7d: sorted, sum %d, min %d, max %d", scene, n, sum, first[si][0], first[si][n - 1])
			delete(first[si])
		}
	}
	fmt.println("All sorts agree.")
}
