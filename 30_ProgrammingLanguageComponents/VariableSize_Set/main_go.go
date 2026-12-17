// Rosetta Code: Variable size/Set - https://rosettacode.org/wiki/Variable_size/Set
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"unsafe"
)

func main() {
	i := 5   // default type is int
	r := '5' // default type is rune (which is int32)
	f := 5.  // default type is float64
	c := 5i  // default type is complex128
	fmt.Println("i:", unsafe.Sizeof(i), "bytes")
	fmt.Println("r:", unsafe.Sizeof(r), "bytes")
	fmt.Println("f:", unsafe.Sizeof(f), "bytes")
	fmt.Println("c:", unsafe.Sizeof(c), "bytes")
	iMin := int8(5)
	rMin := byte('5')
	fMin := float32(5.)
	cMin := complex64(5i)
	fmt.Println("iMin:", unsafe.Sizeof(iMin), "bytes")
	fmt.Println("rMin:", unsafe.Sizeof(rMin), "bytes")
	fmt.Println("fMin:", unsafe.Sizeof(fMin), "bytes")
	fmt.Println("cMin:", unsafe.Sizeof(cMin), "bytes")
}
