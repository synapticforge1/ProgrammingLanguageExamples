// Rosetta Code: Rename a file - https://rosettacode.org/wiki/Rename_a_file
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_odin/ copy of docs/ (removed at the end) so the folder stays unchanged, and skips the filesystem root (needs administrator rights). Windows can briefly lock a just-written directory, so a failed rename is retried. Removal of the work folder is retried too (Windows can briefly hold a deleted file).
package main

import "core:fmt"
import "core:os"
import "core:time"

rename_to :: proc(from, to: string) -> bool {
	for attempt := 0; attempt < 100; attempt += 1 {
		if os.rename(from, to) == nil {
			return true
		}
		time.sleep(20 * time.Millisecond)
	}
	return false
}

// os.remove_all fails on Windows (INVALID_PARAMETER) in this Odin build: remove the known files, then the directories.
remove_work :: proc() {
	for attempt := 0; attempt < 50; attempt += 1 {
		os.remove("work_odin/mydocs/output.txt")
		os.remove("work_odin/docs/output.txt")
		os.remove("work_odin/docs/input.txt")
		os.remove("work_odin/mydocs")
		os.remove("work_odin/docs")
		os.remove("work_odin")
		if !os.exists("work_odin") {
			return
		}
		time.sleep(20 * time.Millisecond)
	}
	fmt.println("cannot remove work_odin")
	os.exit(1)
}

main :: proc() {
	remove_work()
	os.make_directory_all("work_odin/docs")
	os.copy_file("work_odin/docs/input.txt", "docs/input.txt")

	if rename_to("work_odin/docs/input.txt", "work_odin/docs/output.txt") {
		fmt.println("Renamed docs/input.txt to docs/output.txt")
	}
	if rename_to("work_odin/docs", "work_odin/mydocs") {
		fmt.println("Renamed docs to mydocs")
	}
	fmt.printfln("mydocs/output.txt exists: %v", os.exists("work_odin/mydocs/output.txt"))
	remove_work()
	fmt.println("Filesystem root: skipped (needs administrator rights)")
}
