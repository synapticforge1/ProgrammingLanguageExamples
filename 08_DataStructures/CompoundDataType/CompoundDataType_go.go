package main

import "fmt"

// Point is a generic struct where x and y can be of any type T
type Point[T any] struct {
	x T
	y T
}

func main() {
	p := Point[float64]{x: 1.0, y: 2.5} // p is of type Point[float64]
	fmt.Printf("x=%v, y=%v\n", p.x, p.y)
}
