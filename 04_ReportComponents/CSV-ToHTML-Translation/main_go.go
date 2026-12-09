// Rosetta Code: CSV to HTML translation - https://rosettacode.org/wiki/CSV_to_HTML_translation
// Adapted from the Rosetta Code Go solution (GFDL 1.3), updated for the shared test data (explicit escaping of <, > and & instead of html/template, header row in THEAD, indented output). See ATTRIBUTION.md.
package main

import (
	"bytes"
	"encoding/csv"
	"fmt"
	"strings"
)

var c = `Character,Speech
The multitude,The messiah! Show us the messiah!
Brians mother,<angry>Now you listen here! He's not the messiah; he's a very naughty boy! Now go away!</angry>
The multitude,Who are you?
Brians mother,I'm his mother; that's who!
The multitude,Behold his mother! Behold his mother!`

var escaper = strings.NewReplacer("&", "&amp;", "<", "&lt;", ">", "&gt;")

func main() {
	if h, err := csvToHtml(c); err != nil {
		fmt.Println(err)
	} else {
		fmt.Print(h)
	}
}

func csvToHtml(c string) (string, error) {
	data, err := csv.NewReader(bytes.NewBufferString(c)).ReadAll()
	if err != nil {
		return "", err
	}
	var b strings.Builder
	b.WriteString("<TABLE border=\"1\" summary=\"csv2html extra program output\">\n  <THEAD bgcolor=\"yellow\">\n")
	for i, row := range data {
		tag := "TD"
		if i == 0 {
			tag = "TH"
		} else if i == 1 {
			b.WriteString("  </THEAD>\n  <TBODY bgcolor=\"orange\">\n")
		}
		b.WriteString("    <TR>\n")
		for _, cell := range row {
			fmt.Fprintf(&b, "      <%s>%s</%s>\n", tag, escaper.Replace(cell), tag)
		}
		b.WriteString("    </TR>\n")
	}
	b.WriteString("  </TBODY>\n</TABLE>\n")
	return b.String(), nil
}
