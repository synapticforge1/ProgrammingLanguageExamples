// Rosetta Code: Terminal control/Coloured text - https://rosettacode.org/wiki/Terminal_control/Coloured_text
// Based on the Rosetta Code Go solution (GFDL 1.3), the one that prints "\033[31m" sequences, adapted to the shared output. See ATTRIBUTION.md.
// D65: raw ANSI codes (not tput or goncurses). NO_COLOR (which verify sets) is ignored on purpose: the task is to write colour codes.
package main

import (
	"fmt"
	"strings"
)

const reset = "\033[0m"

func main() {
	fmt.Println("\033[31mFATAL ERROR! Cannot write to /boot/vmlinuz-3.2.0-33-generic" + reset)
	fmt.Println("\033[44m\033[33mWhat a cute console!" + reset)
	fmt.Println("This is an \033[1mimportant\033[22m word" + reset)
	fmt.Println("\033[33mRosetta Code!" + reset)
	fmt.Println("\033[36mRosetta Code!" + reset)
	fmt.Println("\033[32mRosetta Code!" + reset)
	fmt.Println("\033[35mRosetta Code!" + reset)
	fmt.Println("\033[43m\033[34m\033[1m" + strings.Repeat(" ", 40) + " == Good Bye!" + reset)
}
