// Rosetta Code: Walk a directory/Recursively - https://rosettacode.org/wiki/Walk_a_directory/Recursively
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to walk the fixture tree rsc/music and print the matches as sorted relative paths. See ATTRIBUTION.md.
package main

import (
    "fmt"
    "os"
    "path/filepath"
    "sort"
)

const root = "rsc/music"

var found []string

func VisitFile(fp string, fi os.FileInfo, err error) error {
    if err != nil {
        fmt.Println(err) // can't walk here,
        return nil       // but continue walking elsewhere
    }
    if fi.IsDir() {
        return nil // not a file.  ignore.
    }
    matched, err := filepath.Match("*.mp3", fi.Name())
    if err != nil {
        fmt.Println(err) // malformed pattern
        return err       // this is fatal.
    }
    if matched {
        rel, _ := filepath.Rel(root, fp)
        found = append(found, filepath.ToSlash(rel))
    }
    return nil
}

func main() {
    filepath.Walk(root, VisitFile)
    sort.Strings(found)
    for _, f := range found {
        fmt.Println(f)
    }
}
