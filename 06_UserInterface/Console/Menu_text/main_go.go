// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed: the menu layout, the Exit item and the loop follow main_py.py (same output in every language).
package main

import (
    "bufio"
    "fmt"
    "os"
    "strconv"
    "strings"
)

var in = bufio.NewReader(os.Stdin)

func menu(choices []string, prompt string) string {
    if len(choices) == 0 {
        return ""
    }
    var c int
    for {
        fmt.Print("\n   M E N U\n\n")
        for i, s := range choices {
            fmt.Printf("%d: %s\n", i+1, s)
        }
        fmt.Print(prompt)
        line, rerr := in.ReadString('\n')
        n, err := strconv.Atoi(strings.TrimSpace(line))
        if rerr != nil && line == "" {
            return "Exit"
        }
        c = n

        if err == nil && c > 0 && c <= len(choices) {
            break
        }
    }
    return choices[c-1]
}

func main() {
    choices := []string{
        "fee fie",
        "huff and puff",
        "mirror mirror",
        "tick tock",
        "Exit",
    }
    for {
        pick := menu(choices, fmt.Sprintf("\nEnter your choice 1 - %d : ", len(choices)))
        if pick == "Exit" {
            fmt.Print("\nGoodbye!\n")
            break
        }
        fmt.Printf("\nYou chose : %s\n", pick)
    }
}
