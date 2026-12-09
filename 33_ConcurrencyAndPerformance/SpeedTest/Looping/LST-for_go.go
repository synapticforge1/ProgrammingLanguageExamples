package main

import (
	"time"
)

func main() {
	st := time.Now()
	var a [100000]int
	for i, _ := range a {
		print(i+1, " ")
	}
	println("")
	elapsed := time.Now()
	println(elapsed.Sub(st))
}
