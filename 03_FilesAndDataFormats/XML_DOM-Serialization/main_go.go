// Rosetta Code: XML/DOM serialization - https://rosettacode.org/wiki/XML/DOM_serialization
// Adapted from the Rosetta Code Go solution (GFDL 1.3), updated for the standard library (encoding/xml replaces the third-party xmldom-go package, which this toolchain lacks). See ATTRIBUTION.md.
package main

import (
	"encoding/xml"
	"fmt"
)

type Root struct {
	XMLName xml.Name `xml:"root"`
	Element string   `xml:"element"`
}

func main() {
	d := Root{Element: "Some text here"}
	out, err := xml.MarshalIndent(d, "", "    ")
	if err != nil {
		fmt.Println(err)
		return
	}
	// the task shows <?xml version="1.0" ?>, which xml.Header does not match: print it ourselves
	fmt.Println(`<?xml version="1.0" ?>`)
	fmt.Println(string(out))
}
