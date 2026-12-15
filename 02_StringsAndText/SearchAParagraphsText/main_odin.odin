// Rosetta Code: Search in paragraph's text - https://rosettacode.org/wiki/Search_in_paragraph's_text
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"
import "core:strings"

main :: proc() {
	data, err := os.read_entire_file_from_path("rsc/Traceback.txt", context.allocator)
	if err != nil {
		fmt.eprintln("cannot read rsc/Traceback.txt")
		os.exit(1)
	}
	raw_text, _ := strings.replace_all(string(data), "\r\n", "\n")

	paragraphs, _ := strings.split(raw_text, "\n\n")
	for p in paragraphs {
		if strings.contains(p, "SystemError") {
			index := strings.index(p, "Traceback (most recent call last):")
			if index != -1 {
				fmt.println(p[index:])
				fmt.println("----------------")
			}
		}
	}
}
