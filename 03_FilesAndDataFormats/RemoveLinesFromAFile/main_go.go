// Rosetta Code: Remove lines from a file - https://rosettacode.org/wiki/Remove_lines_from_a_file
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// removeLines and skip are the RC code (ioutil.ReadAll became io.ReadAll); main copies rsc/input_original.txt into a fresh work_go/ folder (D82), prints, removes 3 lines from line 2, prints again and cleans up. Retries removal (Windows can briefly hold a deleted file).
package main

import (
	"bytes"
	"errors"
	"fmt"
	"io"
	"os"
	"strings"
	"time"
)

// Windows can briefly hold a deleted file: retry the removal up to 50 times, 20 ms apart.
func removeWork() {
	for i := 0; i < 50; i++ {
		os.RemoveAll("work_go")
		if _, err := os.Stat("work_go"); err != nil {
			return
		}
		time.Sleep(20 * time.Millisecond)
	}
	fmt.Println("cannot remove work_go")
	os.Exit(1)
}

func main() {
	removeWork()
	if err := os.MkdirAll("work_go", 0o755); err != nil {
		fmt.Println(err)
		return
	}
	data, err := os.ReadFile("rsc/input_original.txt")
	if err == nil {
		err = os.WriteFile("work_go/input.txt", data, 0o644)
	}
	if err != nil {
		fmt.Println(err)
		return
	}
	printFile("input.txt", "work_go/input.txt", "before removal")
	if err := removeLines("work_go/input.txt", 2, 3); err != nil {
		fmt.Println(err)
	}
	printFile("input.txt", "work_go/input.txt", "after removal of 3 lines starting from the second")
	removeWork()
}

func printFile(name, fn, message string) {
	b, err := os.ReadFile(fn)
	if err != nil {
		fmt.Println(name, "does not exist")
		return
	}
	fmt.Printf("\nContents of %s %s:\n", name, message)
	for _, line := range strings.Split(strings.TrimSuffix(string(b), "\n"), "\n") {
		fmt.Println(strings.TrimSpace(line))
	}
}

func removeLines(fn string, start, n int) (err error) {
	if start < 1 {
		return errors.New("invalid request.  line numbers start at 1.")
	}
	if n < 0 {
		return errors.New("invalid request.  negative number to remove.")
	}
	var f *os.File
	if f, err = os.OpenFile(fn, os.O_RDWR, 0); err != nil {
		return
	}
	defer func() {
		if cErr := f.Close(); err == nil {
			err = cErr
		}
	}()
	var b []byte
	if b, err = io.ReadAll(f); err != nil {
		return
	}
	cut, ok := skip(b, start-1)
	if !ok {
		return fmt.Errorf("less than %d lines", start)
	}
	if n == 0 {
		return nil
	}
	tail, ok := skip(cut, n)
	if !ok {
		return fmt.Errorf("less than %d lines after line %d", n, start)
	}
	t := int64(len(b) - len(cut))
	if err = f.Truncate(t); err != nil {
		return
	}
	if len(tail) > 0 {
		_, err = f.WriteAt(tail, t)
	}
	return
}

func skip(b []byte, n int) ([]byte, bool) {
	for ; n > 0; n-- {
		if len(b) == 0 {
			return nil, false
		}
		x := bytes.IndexByte(b, '\n')
		if x < 0 {
			x = len(b)
		} else {
			x++
		}
		b = b[x:]
	}
	return b, true
}
