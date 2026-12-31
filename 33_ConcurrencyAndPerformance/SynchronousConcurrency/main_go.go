// Rosetta Code: Synchronous concurrency - https://rosettacode.org/wiki/Synchronous_concurrency
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
    "bufio"
    "fmt"
    "log"
    "os"
)

func main() {
    lines := make(chan string)
    count := make(chan int)
    go func() {
        c := 0
        for l := range lines {
            fmt.Println(l)
            c++
        }
        count <- c
    }()

    f, err := os.Open("rsc/input.txt")
    if err != nil {
        log.Fatal(err)
    }
    for s := bufio.NewScanner(f); s.Scan(); {
        lines <- s.Text()
    }
    f.Close()
    close(lines)
    fmt.Printf("Printed %d lines.\n", <-count)
}
