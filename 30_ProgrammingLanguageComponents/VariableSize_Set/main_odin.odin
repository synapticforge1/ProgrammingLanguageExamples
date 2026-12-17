// Rosetta Code: Variable size/Set - https://rosettacode.org/wiki/Variable_size/Set
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

main :: proc() {
	i := 5       // default type is int
	r := '5'     // default type is rune
	f := 5.0     // default type is f64
	c := 5i      // default type is complex128
	fmt.println("i:", size_of(type_of(i)), "bytes")
	fmt.println("r:", size_of(type_of(r)), "bytes")
	fmt.println("f:", size_of(type_of(f)), "bytes")
	fmt.println("c:", size_of(type_of(c)), "bytes")
	iMin := i8(5)
	rMin := u8('5')
	fMin := f32(5.0)
	cMin := complex64(5i)
	fmt.println("iMin:", size_of(type_of(iMin)), "bytes")
	fmt.println("rMin:", size_of(type_of(rMin)), "bytes")
	fmt.println("fMin:", size_of(type_of(fMin)), "bytes")
	fmt.println("cMin:", size_of(type_of(cMin)), "bytes")
}
