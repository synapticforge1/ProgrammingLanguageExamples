// JRMHybridSort - hybrid sort benchmark (original work; not a Rosetta Code task)
// Transliterated from main_py.py.
// The "NumPy engine" is replaced by: structure scan + hand-written base-256 LSD radix sort
// (dense non-negative range) or slices.Sort (pdqsort) otherwise.
package main

import (
	"fmt"
	"os"
	"slices"
	"time"
)

func builtinSort(a []int32) { slices.Sort(a) }

func radixSort(a []int32, mx int32) {
	n := len(a)
	tmp := make([]int32, n)
	src, dst := a, tmp
	for shift := uint(0); shift < 32 && (mx>>shift) > 0; shift += 8 {
		var cnt [257]int
		for i := 0; i < n; i++ {
			cnt[((src[i]>>shift)&255)+1]++
		}
		for i := 0; i < 256; i++ {
			cnt[i+1] += cnt[i]
		}
		for i := 0; i < n; i++ {
			k := (src[i] >> shift) & 255
			dst[cnt[k]] = src[i]
			cnt[k]++
		}
		src, dst = dst, src
	}
	if &src[0] != &a[0] {
		copy(a, src)
	}
}

func engineSort(a []int32) {
	n := len(a)
	isSorted, isRev := true, true
	mn, mx := a[0], a[0]
	for i := 1; i < n; i++ {
		if a[i] < a[i-1] {
			isSorted = false
		}
		if a[i] > a[i-1] {
			isRev = false
		}
		mn = min(mn, a[i])
		mx = max(mx, a[i])
	}
	if isSorted {
		return
	}
	if isRev {
		slices.Reverse(a)
		return
	}
	if int64(mx)-int64(mn) < int64(n)*5 && mn >= 0 {
		radixSort(a, mx)
	} else {
		builtinSort(a)
	}
}

func hybridSort(a []int32) {
	n := len(a)
	if n < 10000 {
		builtinSort(a)
		return
	}
	f, m, l := a[0], a[n/2], a[n-1]
	structured := (f <= m && m <= l) || (f >= m && m >= l)
	if structured {
		builtinSort(a)
	} else {
		engineSort(a)
	}
}

var seed uint64

func lcg() uint32 {
	seed = (seed*1664525 + 1013904223) & 0xFFFFFFFF
	return uint32(seed)
}

func makeData(scene, size int) []int32 {
	d := make([]int32, size)
	seed = 12345
	for i := 0; i < size; i++ {
		switch scene {
		case 0:
			d[i] = 1
		case 1:
			d[i] = int32(i)
		case 2:
			d[i] = int32((lcg() >> 8) % uint32(size+1))
		default:
			d[i] = int32(size - i)
		}
	}
	return d
}

func main() {
	sizes := []int{1000, 10000, 100000, 1000000}
	scenes := []string{"ones", "ascending", "random", "descending"}
	names := []string{"slices_sort_builtin", "RADIX_ENGINE", "GO_HYBRID"}
	ok := true
	fmt.Printf("%-20s", "Algorithm")
	for _, s := range sizes {
		fmt.Printf(" %-10d", s)
	}
	fmt.Println()
	for sc, scene := range scenes {
		fmt.Printf("\n--- Data: %s ---\n", scene)
		for al, name := range names {
			fmt.Printf("%-20s", name)
			for _, n := range sizes {
				d := makeData(sc, n)
				var sum int64
				for _, v := range d {
					sum += int64(v)
				}
				t0 := time.Now()
				switch al {
				case 0:
					builtinSort(d)
				case 1:
					engineSort(d)
				default:
					hybridSort(d)
				}
				el := time.Since(t0).Seconds()
				var sum2 int64
				for i, v := range d {
					sum2 += int64(v)
					if i > 0 && v < d[i-1] {
						ok = false
					}
				}
				if sum != sum2 {
					ok = false
				}
				fmt.Printf("%-11.4f", el)
			}
			fmt.Println()
		}
	}
	if !ok {
		fmt.Println("verified: FAILED")
		os.Exit(1)
	}
	fmt.Println("verified: all results sorted")
}
