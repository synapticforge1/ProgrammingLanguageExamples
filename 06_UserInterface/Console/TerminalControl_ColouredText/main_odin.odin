// Rosetta Code: Terminal control/Coloured text - https://rosettacode.org/wiki/Terminal_control/Coloured_text
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// D65: raw ANSI codes. NO_COLOR (which verify sets) is ignored on purpose: the task is to write colour codes.
package main

import "core:fmt"

reset :: "\x1b[0m"

line :: proc(codes: string, text: string) {
	fmt.printf("%s%s%s\n", codes, text, reset)
}

main :: proc() {
	line("\x1b[31m", "FATAL ERROR! Cannot write to /boot/vmlinuz-3.2.0-33-generic")
	line("\x1b[44m\x1b[33m", "What a cute console!")
	line("", "This is an \x1b[1mimportant\x1b[22m word")
	line("\x1b[33m", "Rosetta Code!")
	line("\x1b[36m", "Rosetta Code!")
	line("\x1b[32m", "Rosetta Code!")
	line("\x1b[35m", "Rosetta Code!")
	line("\x1b[43m\x1b[34m\x1b[1m", "                                         == Good Bye!")
}
