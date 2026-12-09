package main

import "fmt"

func main() {
	array := []int{}
	array = append(array, 1)
	array = append(array, 3)
	array[0] = 2
	fmt.Println(array[0])
}
