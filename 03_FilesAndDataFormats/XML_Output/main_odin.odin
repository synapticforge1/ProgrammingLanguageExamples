// Rosetta Code: XML/Output - https://rosettacode.org/wiki/XML/Output
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Odin's core:encoding/xml only reads XML, so the elements are written by hand with entity substitution.
package main

import "core:fmt"
import "core:strings"

names := [3]string{"April", "Tam O'Shanter", "Emily"}
remarks := [3]string{
	"Bubbly: I'm > Tam and <= Emily",
	"Burns: \"When chapman billies leave the street ...\"",
	"Short & shrift",
}

// Write s with the XML entities substituted; quotes only inside attribute values.
write_escaped :: proc(sb: ^strings.Builder, s: string, in_attribute: bool) {
	for c in s {
		switch c {
		case '&': strings.write_string(sb, "&amp;")
		case '<': strings.write_string(sb, "&lt;")
		case '>': strings.write_string(sb, "&gt;")
		case '"':
			if in_attribute { strings.write_string(sb, "&quot;") } else { strings.write_rune(sb, c) }
		case: strings.write_rune(sb, c)
		}
	}
}

main :: proc() {
	sb := strings.builder_make()
	defer strings.builder_destroy(&sb)
	strings.write_string(&sb, "<CharacterRemarks>\n")
	for name, i in names {
		strings.write_string(&sb, "    <Character name=\"")
		write_escaped(&sb, name, true)
		strings.write_string(&sb, "\">")
		write_escaped(&sb, remarks[i], false)
		strings.write_string(&sb, "</Character>\n")
	}
	strings.write_string(&sb, "</CharacterRemarks>")
	fmt.println(strings.to_string(sb))
}
