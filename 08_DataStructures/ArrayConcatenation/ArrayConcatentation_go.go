package main

import (
	"fmt"
)

func main() {
	aSlice := []int{1, 2, 3, 4, 5}
	bSlice := make([]int, 5)
	for i := range bSlice {
		bSlice[i] = 6
	}
	cSlice := concatenateSlices(aSlice, bSlice)
	fmt.Printf("%v ~ %v => %v\n", aSlice, bSlice, cSlice)
}

func concatenateSlices[T any](x []T, y []T) []T {
	concat := make([]T, len(x)+len(y))
	copy(concat, x)
	copy(concat[len(x):], y)
	return concat
}
