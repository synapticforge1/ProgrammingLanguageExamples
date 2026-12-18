// Rosetta Code: Secure temporary file - https://rosettacode.org/wiki/Secure_temporary_file
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared output (io/ioutil is os.CreateTemp and io.ReadAll now). See ATTRIBUTION.md.
package main

import (
	"fmt"
	"io"
	"log"
	"os"
)

func exists(name string) bool {
	_, err := os.Stat(name)
	return err == nil
}

func main() {
	f, err := os.CreateTemp("", "foo")
	if err != nil {
		log.Fatal(err)
	}
	name := f.Name()
	defer func() {
		f.Close()
		os.Remove(name)
		fmt.Printf("Cleanup Check - Exists: %t\n", exists(name))
	}()
	fmt.Printf("Temporary file created exclusively - Exists: %t\n", exists(name))

	// … use the file via 'f' …
	fmt.Fprint(f, "Hello, temporary file")
	f.Seek(0, 0)
	d, err := io.ReadAll(f)
	if err != nil {
		log.Fatal(err)
	}
	fmt.Printf("Wrote and read back: %s\n", d)

	// The deferred function closes and removes the
	// temporary file here (or on any return of this function).
}
