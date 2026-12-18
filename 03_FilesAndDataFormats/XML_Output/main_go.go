// Rosetta Code: XML/Output - https://rosettacode.org/wiki/XML/Output
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data: encoding/xml writes ' and " as &#39; and &#34;, which are put back as the plain characters (the same XML). See ATTRIBUTION.md.
package main

import (
    "encoding/xml"
    "fmt"
    "strings"
)

// Function required by task description.
func xRemarks(r CharacterRemarks) (string, error) {
    b, err := xml.MarshalIndent(r, "", "    ")
    return string(b), err
}

// Task description allows the function to take "a single mapping..."
// This data structure represents a mapping.
type CharacterRemarks struct {
    Character []crm
}

type crm struct {
    Name   string `xml:"name,attr"`
    Remark string `xml:",chardata"`
}

func main() {
    x, err := xRemarks(CharacterRemarks{[]crm{
        {`April`, `Bubbly: I'm > Tam and <= Emily`},
        {`Tam O'Shanter`, `Burns: "When chapman billies leave the street ..."`},
        {`Emily`, `Short & shrift`},
    }})
    if err != nil {
        x = err.Error()
    }
    x = strings.NewReplacer("&#39;", "'", "&#34;", `"`).Replace(x)
    fmt.Println(x)
}
