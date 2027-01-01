// Original benchmark from this collection (not a Rosetta Code task): Calc_N
// Transliterated from main_rs.rs.
package main

import (
	"fmt"
	"os"
	"runtime"
	"sync"
	"sync/atomic"
	"time"
)

func partial(n, a1 int64) int64 {
	var acc int64
	r1 := n - a1
	for a2 := a1; a2 <= r1/7; a2++ {
		r2 := r1 - a2
		x2 := a1 ^ a2
		for a3 := a2; a3 <= r2/6; a3++ {
			r3 := r2 - a3
			x3 := x2 ^ a3
			for a4 := a3; a4 <= r3/5; a4++ {
				r4 := r3 - a4
				x4 := x3 ^ a4
				for a5 := a4; a5 <= r4/4; a5++ {
					r5 := r4 - a5
					x5 := x4 ^ a5
					for a6 := a5; a6 <= r5/3; a6++ {
						r6 := r5 - a6
						x6 := x5 ^ a6
						for a7 := a6; a7 <= r6/2; a7++ {
							a8 := r6 - a7
							acc += x6 ^ a7 ^ a8
						}
					}
				}
			}
		}
	}
	return acc
}

func calcN(n int64) {
	t1 := time.Now()
	maxA1 := n / 8
	var next int64 = 0
	var total int64
	var wg sync.WaitGroup
	for i := 0; i < runtime.NumCPU(); i++ {
		wg.Add(1)
		go func() {
			defer wg.Done()
			var sum int64
			for {
				a1 := atomic.AddInt64(&next, 1)
				if a1 > maxA1 {
					break
				}
				sum += partial(n, a1)
			}
			atomic.AddInt64(&total, sum)
		}()
	}
	wg.Wait()
	fmt.Printf("n = %d, ans = %d\n", n, total)
	fmt.Fprintf(os.Stderr, "n = %d, cost = %.6fs\n", n, time.Since(t1).Seconds())
}

func main() {
	for _, n := range []int64{100, 160, 300, 400, 500, 600} {
		calcN(n)
	}
}
