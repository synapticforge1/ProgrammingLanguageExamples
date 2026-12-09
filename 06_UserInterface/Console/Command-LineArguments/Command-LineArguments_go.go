package main

import (
	"fmt"
	"os"
)

func main() {
	fmt.Printf("This program is named %s.\n", os.Args[0])
	for i, arg := range os.Args[1:] {
		fmt.Printf("the argument #%d is %s\n", i+1, arg)
	}
}
