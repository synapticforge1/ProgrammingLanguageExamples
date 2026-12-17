// Rosetta Code: User input/Text - https://rosettacode.org/wiki/User_input/Text
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
    "bufio"
    "fmt"
    "os"
    "strconv"
    "strings"
)

func main() {
    in := bufio.NewReader(os.Stdin)

    fmt.Print("Enter a Number: ")
    s, err := in.ReadString('\n')
    if err != nil && s == "" {
        fmt.Println(err)
        return
    }
    n, err := strconv.Atoi(strings.TrimSpace(s))
    if err != nil {
        fmt.Println("Error: Please enter a valid integer for the number.")
        return
    }

    fmt.Print("Enter a String: ")
    s, _ = in.ReadString('\n')
    s = strings.TrimRight(s, "\r\n")

    fmt.Printf("\n--- Results ---\nYour input:\n %d %s\n", n, s)
}
