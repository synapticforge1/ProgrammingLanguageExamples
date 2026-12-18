// Rosetta Code: Rename a file - https://rosettacode.org/wiki/Rename_a_file
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_go/ copy of docs/ (removed at the end) so the folder stays unchanged, and skips the filesystem root (needs administrator rights). Windows can briefly lock a just-written directory, so its rename is retried. Removal of the work folder is retried too (Windows can briefly hold a deleted file).
package main

import (
	"fmt"
	"os"
	"time"
)

// removeWork retries while the folder is still there (Windows can briefly hold a deleted file).
func removeWork() {
	for attempt := 0; attempt < 50; attempt++ {
		os.RemoveAll("work_go")
		if _, err := os.Stat("work_go"); err != nil {
			return
		}
		time.Sleep(20 * time.Millisecond)
	}
	os.Exit(1)
}

func main() {
	removeWork()
	os.MkdirAll("work_go/docs", 0o755)
	data, _ := os.ReadFile("docs/input.txt")
	os.WriteFile("work_go/docs/input.txt", data, 0o644)

	if os.Rename("work_go/docs/input.txt", "work_go/docs/output.txt") == nil {
		fmt.Println("Renamed docs/input.txt to docs/output.txt")
	}
	for attempt := 0; attempt < 100; attempt++ {
		if os.Rename("work_go/docs", "work_go/mydocs") == nil {
			fmt.Println("Renamed docs to mydocs")
			break
		}
		time.Sleep(20 * time.Millisecond)
	}
	_, err := os.Stat("work_go/mydocs/output.txt")
	fmt.Printf("mydocs/output.txt exists: %t\n", err == nil)
	removeWork()
	fmt.Println("Filesystem root: skipped (needs administrator rights)")
}
