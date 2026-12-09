// Rosetta Code: Compare sorting algorithms' performance - https://rosettacode.org/wiki/Compare_sorting_algorithms'_performance
// Transliterated from main_java.java (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import time

fn bubble_sort(mut a []int) {
	mut n := a.len
	for n != 0 {
		mut n2 := 0
		for i := 1; i < n; i++ {
			if a[i - 1] > a[i] {
				a[i], a[i - 1] = a[i - 1], a[i]
				n2 = i
			}
		}
		n = n2
	}
}

fn insertion_sort(mut a []int) {
	for index := 1; index < a.len; index++ {
		value := a[index]
		mut sub := index - 1
		for sub >= 0 && a[sub] > value {
			a[sub + 1] = a[sub]
			sub--
		}
		a[sub + 1] = value
	}
}

fn quick_rec(mut a []int, first int, last int) {
	if last - first < 1 {
		return
	}
	pivot := a[first + (last - first) / 2]
	mut left := first
	mut right := last
	for left <= right {
		for a[left] < pivot {
			left++
		}
		for a[right] > pivot {
			right--
		}
		if left <= right {
			a[left], a[right] = a[right], a[left]
			left++
			right--
		}
	}
	if first < right {
		quick_rec(mut a, first, right)
	}
	if left < last {
		quick_rec(mut a, left, last)
	}
}

fn quick_sort(mut a []int) {
	quick_rec(mut a, 0, a.len - 1)
}

fn radix_sort(mut a []int) {
	mut max := a[0]
	for v in a {
		if v > max {
			max = v
		}
	}
	mut exponent := 1
	for max / exponent > 0 {
		mut output := []int{len: a.len}
		mut count := []int{len: 10}
		for v in a {
			count[(v / exponent) % 10]++
		}
		for i in 1 .. 10 {
			count[i] += count[i - 1]
		}
		for i := a.len - 1; i >= 0; i-- {
			t := (a[i] / exponent) % 10
			output[count[t] - 1] = a[i]
			count[t]--
		}
		for i in 0 .. a.len {
			a[i] = output[i]
		}
		exponent *= 10
	}
}

fn shell_sort(mut a []int) {
	for gap in [701, 301, 132, 57, 23, 10, 4, 1] { // Marcin Ciura's gap sequence
		for i := gap; i < a.len; i++ {
			temp := a[i]
			mut j := i
			for j >= gap && a[j - gap] > temp {
				a[j] = a[j - gap]
				j -= gap
			}
			a[j] = temp
		}
	}
}

fn ones(n int) []int {
	return []int{len: n, init: 1}
}

fn ascending(n int) []int {
	return []int{len: n, init: index + 1}
}

// Fixed-seed LCG so every language produces the same sequence
fn random(n int) []int {
	mut state := u32(12345)
	mut r := []int{len: n}
	for i in 0 .. n {
		state = (state * u32(1103515245) + u32(12345)) & u32(0x7fffffff)
		r[i] = 1 + int((state >> 8) % u32(10 * n))
	}
	return r
}

fn main() {
	sort_titles := ['Bubble', 'Insert', 'Quick', 'Radix', 'Shell']
	seq_titles := ['All Ones', 'Ascending', 'Random']
	for n in [1, 10, 100, 300] {
		for i in 0 .. 3 {
			for j in 0 .. 5 {
				mut a := match i {
					0 { ones(n) }
					1 { ascending(n) }
					else { random(n) }
				}
				sw := time.new_stopwatch()
				match j {
					0 { bubble_sort(mut a) }
					1 { insertion_sort(mut a) }
					2 { quick_sort(mut a) }
					3 { radix_sort(mut a) }
					else { shell_sort(mut a) }
				}
				micros := sw.elapsed().microseconds()
				mut ok := true
				mut sum := 0
				for k in 0 .. a.len {
					if k > 0 && a[k - 1] > a[k] {
						ok = false
					}
					sum += a[k]
				}
				println('${seq_titles[i]} ${sort_titles[j]} n=${n} sorted=${ok} sum=${sum}')
				eprintln('time ${seq_titles[i]} ${sort_titles[j]} n=${n}: ${micros} us')
			}
		}
	}
}
