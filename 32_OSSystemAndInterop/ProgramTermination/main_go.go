// Rosetta Code: Program termination - https://rosettacode.org/wiki/Program_termination
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared output (D41: cleanup, then exit with status 0). See ATTRIBUTION.md.
// Cleanup is a deferred function; returning from main runs it (os.Exit would skip it, as the RC page notes).
package main

import "fmt"

const problem = true

func cleanup() {
    fmt.Println("Cleanup: exit handler ran")
}

func main() {
    fmt.Println("The program is running")
    defer cleanup()
    if problem {
        fmt.Println("A problem occurred: exiting early with status 0")
        return
    }
    fmt.Println("This line won't be printed")
}
