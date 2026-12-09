package main

/*
#cgo LDFLAGS: -ladd
#include <stdint.h>

// Declare the C function (from the shared library) we want to use
int32_t add(int32_t num1, int32_t num2);
*/
import "C"
import "fmt"

func main() {
	// Call the C function directly
	result := C.add(1, 2)
	fmt.Println(result)
}
