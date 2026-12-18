// Rosetta Code: Write entire file - https://rosettacode.org/wiki/Write_entire_file
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_go/ folder and removes it at the end, so the example folder stays unchanged. Retries removal (Windows can briefly hold a deleted file).
package main

import (
	"fmt"
	"io/ioutil"
	"os"
	"time"
)

// removeWork removes the work folder, retrying while it still exists (Windows can briefly hold a deleted file).
func removeWork() {
	for i := 0; i < 50; i++ {
		os.RemoveAll("work_go")
		if _, err := os.Stat("work_go"); os.IsNotExist(err) {
			return
		}
		time.Sleep(20 * time.Millisecond)
	}
}

func main() {
	removeWork()
	os.MkdirAll("work_go", 0755)
	defer removeWork()

	oldText := []byte("Old content, longer than the new text.")
	ioutil.WriteFile("work_go/filename.txt", oldText, 0644)
	fmt.Printf("wrote filename.txt (%d bytes)\n", len(oldText))

	newText := []byte("Sample text.")
	ioutil.WriteFile("work_go/filename.txt", newText, 0644)
	fmt.Printf("overwrote filename.txt (%d bytes)\n", len(newText))

	back, _ := ioutil.ReadFile("work_go/filename.txt")
	fmt.Printf("read back: %s\n", back)
}
