// Rosetta Code: Write language name in 3D ASCII - https://rosettacode.org/wiki/Write_language_name_in_3D_ASCII
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

main :: proc() {
	rows := [?]string{
		" ____                                      __         __",
		"/\\  _`\\                                   /\\ \\__     /\\ \\__",
		"\\ \\ \\L\\ \\      ___      ____     __       \\ \\ ,_\\    \\ \\ ,_\\      __",
		" \\ \\ ,  /     / __`\\   /',__\\   /'__`\\     \\ \\ \\/     \\ \\ \\/    /'__`\\",
		"  \\ \\ \\\\ \\   /\\ \\L\\ \\ /\\__, `\\ /\\  __/      \\ \\ \\_     \\ \\ \\_  /\\ \\L\\.\\_",
		"   \\ \\_\\ \\_\\ \\ \\____/ \\/\\____/ \\ \\____\\      \\ \\__\\     \\ \\__\\ \\ \\__/.\\_\\",
		"    \\/_/\\/ /  \\/___/   \\/___/   \\/____/       \\/__/      \\/__/  \\/__/\\/_/",
	}
	for row in rows {
		fmt.println(row)
	}
}
