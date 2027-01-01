// Rosetta Code: Compare sorting algorithms' performance - https://rosettacode.org/wiki/Compare_sorting_algorithms'_performance
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"
import "core:time"

fill_constant: int

fillwithconst :: proc(v: []int, n: int) {
	for i in 0 ..< n do v[i] = fill_constant
}

fillwithrange :: proc(v: []int, n: int) {
	for i in 0 ..< n do v[i] = i + 1
}

// fixed-seed LCG instead of rand() so every language produces the same sequence
shuffledrange :: proc(v: []int, n: int) {
	state: u32 = 12345
	for i in 0 ..< n {
		state = (state * 1103515245 + 12345) & 0x7fffffff
		v[i] = 1 + int((state >> 8) % u32(10 * n))
	}
}

bubble_sort :: proc(a: []int, size: int) {
	n := size
	for n != 0 {
		n2 := 0
		for i in 1 ..< n {
			if a[i - 1] > a[i] {
				a[i], a[i - 1] = a[i - 1], a[i]
				n2 = i
			}
		}
		n = n2
	}
}

insertion_sort :: proc(a: []int, size: int) {
	for index in 1 ..< size {
		value := a[index]
		sub := index - 1
		for sub >= 0 && a[sub] > value {
			a[sub + 1] = a[sub]
			sub -= 1
		}
		a[sub + 1] = value
	}
}

quick_rec :: proc(a: []int, first, last: int) {
	if last - first < 1 do return
	pivot := a[first + (last - first) / 2]
	left, right := first, last
	for left <= right {
		for a[left] < pivot do left += 1
		for a[right] > pivot do right -= 1
		if left <= right {
			a[left], a[right] = a[right], a[left]
			left += 1
			right -= 1
		}
	}
	if first < right do quick_rec(a, first, right)
	if left < last do quick_rec(a, left, last)
}

quick_sort :: proc(a: []int, size: int) {
	quick_rec(a, 0, size - 1)
}

radix_sort :: proc(a: []int, size: int) {
	output := make([]int, size)
	defer delete(output)
	max := a[0]
	for i in 1 ..< size {
		if a[i] > max do max = a[i]
	}
	for exponent := 1; max / exponent > 0; exponent *= 10 {
		count: [10]int
		for i in 0 ..< size do count[(a[i] / exponent) % 10] += 1
		for i in 1 ..= 9 do count[i] += count[i - 1]
		for i := size - 1; i >= 0; i -= 1 {
			t := (a[i] / exponent) % 10
			output[count[t] - 1] = a[i]
			count[t] -= 1
		}
		for i in 0 ..< size do a[i] = output[i]
	}
}

shell_sort :: proc(a: []int, size: int) {
	gaps := [8]int{701, 301, 132, 57, 23, 10, 4, 1} // Marcin Ciura's gap sequence
	for gap in gaps {
		for i in gap ..< size {
			temp := a[i]
			j := i
			for j >= gap && a[j - gap] > temp {
				a[j] = a[j - gap]
				j -= gap
			}
			a[j] = temp
		}
	}
}

Action :: proc(a: []int, n: int)

main :: proc() {
	seqnames := [3]string{"All Ones", "Ascending", "Random"}
	seqs := [3]Action{fillwithconst, fillwithrange, shuffledrange}
	sortnames := [5]string{"Bubble", "Insert", "Quick", "Radix", "Shell"}
	sorts := [5]Action{bubble_sort, insertion_sort, quick_sort, radix_sort, shell_sort}
	datlengths := [4]int{1, 10, 100, 300}
	tobesorted: [300]int

	fill_constant = 1

	for n in datlengths {
		for j in 0 ..< 3 {
			for i in 0 ..< 5 {
				ok := true
				sum := 0
				seqs[j](tobesorted[:], n)
				t0 := time.now()
				sorts[i](tobesorted[:], n)
				d := time.since(t0)
				for z in 0 ..< n {
					if z > 0 && tobesorted[z - 1] > tobesorted[z] do ok = false
					sum += tobesorted[z]
				}
				fmt.printfln("%s %s n=%d sorted=%s sum=%d", seqnames[j], sortnames[i], n, ok ? "true" : "false", sum)
				fmt.eprintfln("time %s %s n=%d: %.0f us", seqnames[j], sortnames[i], n, time.duration_microseconds(d))
			}
		}
	}
	os.exit(0)
}
