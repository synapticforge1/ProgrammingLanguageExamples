// Rosetta Code: Truncate a file - https://rosettacode.org/wiki/Truncate_a_file
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"os"
	"time"
)

// removeWork retries removal (Windows can briefly hold a deleted file).
func removeWork(dir string) {
	for i := 0; i < 50; i++ {
		os.RemoveAll(dir)
		if _, err := os.Stat(dir); os.IsNotExist(err) {
			return
		}
		time.Sleep(20 * time.Millisecond)
	}
	panic("cannot remove " + dir)
}

// truncateFile checks the two error cases of the task, then truncates with os.Truncate (the RC solution).
func truncateFile(name string, newSize int64) {
	fi, err := os.Stat(name)
	if err != nil {
		fmt.Println("File not found")
		return
	}
	if newSize >= fi.Size() {
		fmt.Println("Requested file size isn't less than existing size")
		return
	}
	if err := os.Truncate(name, newSize); err != nil {
		fmt.Println(err)
		return
	}
	fmt.Printf("Truncated test.txt to %d bytes\n", newSize)
}

func size(name string) int64 {
	fi, err := os.Stat(name)
	if err != nil {
		panic(err)
	}
	return fi.Size()
}

func main() {
	work := "work_go"
	removeWork(work)
	if err := os.MkdirAll(work, 0o755); err != nil {
		panic(err)
	}
	data, err := os.ReadFile("rsc/test.txt")
	if err != nil {
		panic(err)
	}
	path := work + "/test.txt"
	if err := os.WriteFile(path, data, 0o644); err != nil {
		panic(err)
	}
	fmt.Printf("before: test.txt has %d bytes\n", size(path))
	truncateFile(path, 10)
	text, _ := os.ReadFile(path)
	fmt.Printf("after: test.txt has %d bytes: %s\n", size(path), text)
	truncateFile(path, 10)
	truncateFile(work+"/missing.txt", 5)
	removeWork(work)
}
