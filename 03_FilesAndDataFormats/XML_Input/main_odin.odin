// Rosetta Code: XML/Input - https://rosettacode.org/wiki/XML/Input
// Transliterated from main_py.py (Rosetta Code has no Odin solution), using Odin's core:encoding/xml. Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:encoding/xml"
import "core:fmt"

XML_TEXT :: `
<Students>
    <Student Name="April" Gender="F" DateOfBirth="1989-01-02" />
    <Student Name="Bob" Gender="M"  DateOfBirth="1990-03-04" />
    <Student Name="Chad" Gender="M"  DateOfBirth="1991-05-06" />
    <Student Name="Dave" Gender="M"  DateOfBirth="1992-07-08">
        <Pet Type="dog" Name="Rover" />
    </Student>
    <Student DateOfBirth="1993-09-10" Gender="F" Name="&#x00C9;mily" />
</Students>
`

main :: proc() {
	doc, err := xml.parse_string(XML_TEXT)
	if err != .None {
		fmt.println("parse error:", err)
		return
	}
	defer xml.destroy(doc)

	for element in doc.elements {
		if element.ident != "Student" {
			continue
		}
		for attr in element.attribs {
			if attr.key == "Name" {
				fmt.println(attr.val)
			}
		}
	}
}
