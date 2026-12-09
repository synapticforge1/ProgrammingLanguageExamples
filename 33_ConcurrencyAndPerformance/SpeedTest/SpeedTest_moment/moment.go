package main

import "fmt"

func mom(w float64, l float64) float64 {
	return w * l * l / 8.0
}

func main() {
	fmt.Printf("%f", mom(100.0, 10.0))
}
