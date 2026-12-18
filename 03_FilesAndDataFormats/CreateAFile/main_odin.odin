// Rosetta Code: Create a file - https://rosettacode.org/wiki/Create_a_file
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in work_odin/ and skips the filesystem root (D82); removal retries (Windows can briefly hold a deleted file).
package main

import "core:fmt"
import "core:os"
import "core:time"

// Windows can briefly hold a deleted file, so removal retries.
remove_work :: proc() {
	for _ in 0 ..< 50 {
		os.remove("work_odin/output.txt")
		os.remove("work_odin/docs")
		os.remove("work_odin")
		if !os.exists("work_odin") {
			return
		}
		time.sleep(20 * time.Millisecond)
	}
}

main :: proc() {
	remove_work()
	if err := os.make_directory_all("work_odin"); err != nil {
		fmt.println(err)
		return
	}

	if err := os.make_directory("work_odin/docs"); err != nil {
		fmt.println(err)
	} else {
		fmt.println("docs successfully created")
	}

	if f, err := os.create("work_odin/output.txt"); err != nil {
		fmt.println(err)
	} else {
		os.close(f)
		fmt.println("output.txt successfully created")
	}

	fmt.println("Filesystem root skipped (D82): creating files there needs administrator rights")
	remove_work()
}
