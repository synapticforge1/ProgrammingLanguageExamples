// Rosetta Code: Read entire file - https://rosettacode.org/wiki/Read_entire_file
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"io/ioutil"
	"log"
)

func main() {
	data, err := ioutil.ReadFile("rsc/input.txt")
	if err != nil {
		log.Fatal(err)
	}
	sv := string(data)
	fmt.Println(sv)
}
