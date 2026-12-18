// Rosetta Code: Secure temporary file - https://rosettacode.org/wiki/Secure_temporary_file
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"

main :: proc() {
	// create_temp_file opens a new file exclusively (Create and Excl flags) under a random name
	f, err := os.create_temp_file("", "example_*.tmp")
	if err != nil {
		fmt.println(err)
		return
	}
	name := fmt.aprint(os.name(f))
	fmt.printfln("Temporary file created exclusively - Exists: %t", os.exists(name))

	os.write_string(f, "Hello, temporary file")
	os.seek(f, 0, .Start)
	buf: [64]byte
	n, _ := os.read(f, buf[:])
	fmt.printfln("Wrote and read back: %s", string(buf[:n]))
	os.close(f)

	os.remove(name)
	fmt.printfln("Cleanup Check - Exists: %t", os.exists(name))
}
