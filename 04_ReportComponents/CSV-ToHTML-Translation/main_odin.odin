// Rosetta Code: CSV to HTML translation - https://rosettacode.org/wiki/CSV_to_HTML_translation
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

INPUT :: "Character,Speech\n" +
	"The multitude,The messiah! Show us the messiah!\n" +
	"Brians mother,<angry>Now you listen here! He's not the messiah; he's a very naughty boy! Now go away!</angry>\n" +
	"The multitude,Who are you?\n" +
	"Brians mother,I'm his mother; that's who!\n" +
	"The multitude,Behold his mother! Behold his mother!"

escape :: proc(s: string) -> string {
	b: strings.Builder
	for ch in s {
		switch ch {
		case '<': strings.write_string(&b, "&lt;")
		case '>': strings.write_string(&b, "&gt;")
		case '&': strings.write_string(&b, "&amp;")
		case: strings.write_rune(&b, ch)
		}
	}
	return strings.to_string(b)
}

main :: proc() {
	b: strings.Builder
	strings.write_string(&b, "<TABLE border=\"1\" summary=\"csv2html extra program output\">\n  <THEAD bgcolor=\"yellow\">\n")
	rows := strings.split(INPUT, "\n")
	for row, i in rows {
		tag := "TD"
		if i == 0 {
			tag = "TH"
		} else if i == 1 {
			strings.write_string(&b, "  </THEAD>\n  <TBODY bgcolor=\"orange\">\n")
		}
		strings.write_string(&b, "    <TR>\n")
		for cell in strings.split(row, ",") {
			fmt.sbprintf(&b, "      <%s>%s</%s>\n", tag, escape(cell), tag)
		}
		strings.write_string(&b, "    </TR>\n")
	}
	strings.write_string(&b, "  </TBODY>\n</TABLE>\n")
	fmt.print(strings.to_string(b))
}
