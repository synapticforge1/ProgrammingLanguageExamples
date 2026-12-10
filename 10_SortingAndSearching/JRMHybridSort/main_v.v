// Original benchmark from this collection (not a Rosetta Code task): JRMHybridSort
// Transliterated from main_py.py.
// Changed (D29): timings to stderr; shared minstd data and a sorted/sum check on stdout.
// The "NumPy engine" is replaced by: structure scan + hand-written base-256 LSD radix sort
// (dense non-negative range) or V's built-in array sort() otherwise.
import time

fn builtin_sort(mut a []int) {
	a.sort()
}

fn radix_sort(mut a []int, mx int) {
	n := a.len
	mut tmp := []int{len: n}
	mut in_a := true
	mut shift := 0
	for shift < 32 && (mx >> shift) > 0 {
		mut cnt := []int{len: 257}
		if in_a {
			for i in 0 .. n {
				cnt[((a[i] >> shift) & 255) + 1]++
			}
			for i in 0 .. 256 {
				cnt[i + 1] += cnt[i]
			}
			for i in 0 .. n {
				k := (a[i] >> shift) & 255
				tmp[cnt[k]] = a[i]
				cnt[k]++
			}
		} else {
			for i in 0 .. n {
				cnt[((tmp[i] >> shift) & 255) + 1]++
			}
			for i in 0 .. 256 {
				cnt[i + 1] += cnt[i]
			}
			for i in 0 .. n {
				k := (tmp[i] >> shift) & 255
				a[cnt[k]] = tmp[i]
				cnt[k]++
			}
		}
		in_a = !in_a
		shift += 8
	}
	if !in_a {
		for i in 0 .. n {
			a[i] = tmp[i]
		}
	}
}

fn engine_sort(mut a []int) {
	n := a.len
	mut is_sorted := true
	mut is_rev := true
	mut mn := a[0]
	mut mx := a[0]
	for i in 1 .. n {
		if a[i] < a[i - 1] {
			is_sorted = false
		}
		if a[i] > a[i - 1] {
			is_rev = false
		}
		if a[i] < mn {
			mn = a[i]
		}
		if a[i] > mx {
			mx = a[i]
		}
	}
	if is_sorted {
		return
	}
	if is_rev {
		a.reverse_in_place()
		return
	}
	if mx - mn < n * 5 && mn >= 0 {
		radix_sort(mut a, mx)
	} else {
		builtin_sort(mut a)
	}
}

fn hybrid_sort(mut a []int) {
	n := a.len
	if n < 10000 {
		builtin_sort(mut a)
		return
	}
	f := a[0]
	m := a[n / 2]
	l := a[n - 1]
	structured := (f <= m && m <= l) || (f >= m && m >= l)
	if structured {
		builtin_sort(mut a)
	} else {
		engine_sort(mut a)
	}
}

fn make_data(scene int, size int) []int {
	mut d := []int{len: size}
	// Park-Miller "minstd": state starts at 1 for each size.
	mut seed := u64(1)
	for i in 0 .. size {
		d[i] = match scene {
			0 { 1 }
			1 { i }
			2 {
				seed = seed * 48271 % 2147483647
				int(seed % u64(size + 1))
			}
			else { size - i }
		}
	}
	return d
}

fn pad(s string, w int) string {
	if s.len >= w {
		return s
	}
	return s + ' '.repeat(w - s.len)
}

fn main() {
	sizes := [1000, 10000, 100000, 1000000]
	scenes := ['ones', 'ascending', 'random', 'descending']
	names := ['array_sort_builtin', 'RADIX_ENGINE', 'V_HYBRID']
	mut head := pad('Algorithm', 20)
	for s in sizes {
		head += ' ' + pad(s.str(), 10)
	}
	eprintln(head)
	for sc in 0 .. 4 {
		eprintln('\n--- Data: ${scenes[sc]} ---')
		mut first := [][]int{len: 4} // the first algorithm's result for each size
		mut agree := [true, true, true, true] // every result so far sorted and equal to the first
		for al in 0 .. 3 {
			mut row := pad(names[al], 20)
			for si, n in sizes {
				mut d := make_data(sc, n)
				mut sum := i64(0)
				for v in d {
					sum += v
				}
				sw := time.new_stopwatch()
				match al {
					0 { builtin_sort(mut d) }
					1 { engine_sort(mut d) }
					else { hybrid_sort(mut d) }
				}
				el := f64(sw.elapsed().nanoseconds()) / 1e9
				mut sum2 := i64(0)
				for i in 0 .. n {
					sum2 += d[i]
					if i > 0 && d[i] < d[i - 1] {
						agree[si] = false
					}
				}
				if sum != sum2 {
					agree[si] = false
				}
				if al == 0 {
					first[si] = d.clone()
				} else if d != first[si] {
					agree[si] = false
				}
				row += pad('${el:.4f}', 11)
			}
			eprintln(row)
		}
		for si, n in sizes {
			if !agree[si] {
				println('MISMATCH in ${scenes[sc]} ${n}')
				exit(1)
			}
			mut sum := i64(0)
			for v in first[si] {
				sum += v
			}
			ns := n.str()
			println(pad(scenes[sc], 10) + ' ' + ' '.repeat(7 - ns.len) + ns + ': sorted, sum ${sum}, min ${first[si][0]}, max ${first[si][n - 1]}')
		}
	}
	println('All sorts agree.')
}
