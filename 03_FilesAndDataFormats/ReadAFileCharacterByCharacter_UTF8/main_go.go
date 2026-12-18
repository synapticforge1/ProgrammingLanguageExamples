// Rosetta Code: Read a file character by character/UTF8 - https://rosettacode.org/wiki/Read_a_file_character_by_character/UTF8
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC code: it read standard input and its loop ran while err != nil; it now reads rsc/input.txt and stops at the error (io.EOF).
package main

import (
    "bufio"
    "fmt"
    "io"
    "os"
)

func Runer(r io.RuneReader) func() (rune, error) {
    return func() (rune, error) {
        c, _, err := r.ReadRune()
        return c, err
    }
}

func main() {
    f, err := os.Open("rsc/input.txt")
    if err != nil {
        fmt.Println("An error occurred:", err)
        return
    }
    defer f.Close()
    runes := Runer(bufio.NewReader(f))
    for r, err := runes(); err == nil; r, err = runes() {
        fmt.Printf("%c\n", r)
    }
}
