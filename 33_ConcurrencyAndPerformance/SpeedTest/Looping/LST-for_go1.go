package main

import (
	"time"
)

func runner() {
	for i := 1; i <= 100000; i++ {
		print(i, " ")
	}
	println("")
}

func main() {
	st := time.Now()
	runner()
	//elapsed := time.Now()
	//fmt.Println(elapsed.Sub(st))
	println(time.Since(st).Milliseconds(), " ms")
}
