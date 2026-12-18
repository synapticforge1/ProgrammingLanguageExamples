// Rosetta Code: Read a file character by character/UTF8 - https://rosettacode.org/wiki/Read_a_file_character_by_character/UTF8
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"

main :: proc() {
	data, err := os.read_entire_file_from_path("rsc/input.txt", context.allocator)
	if err != nil {
		fmt.println("An error occurred: can not read rsc/input.txt")
		return
	}
	defer delete(data)

	// Ranging over a string yields one UTF-8 character (rune) at a time.
	for r in string(data) {
		fmt.printfln("%c", r)
	}
}
