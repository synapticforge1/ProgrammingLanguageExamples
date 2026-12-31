// Rosetta Code: Two's complement - https://rosettacode.org/wiki/Two's_complement
// Transliterated from main_py.py (Rosetta Code has no Go solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "fmt"

func main() {
	for _, n := range []int32{0, 1, -1, 42, -42, 2147483647, -2147483648} {
		b := uint32(n)
		plusOne := ^b + 1
		fmt.Printf("n=%d bits=%032b flipped=%032b plus_one=%032b result=%d\n", n, b, ^b, plusOne, int32(plusOne))
	}
}
