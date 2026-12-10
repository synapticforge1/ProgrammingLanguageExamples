// Rosetta Code: Create an HTML table - https://rosettacode.org/wiki/Create_an_HTML_table
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

// The random numbers are replaced by one fixed table.
DATA :: [5][3]int{
	{4821, 7305, 1962}, {9140, 2577, 6038}, {3316, 8891, 5724},
	{7059, 1483, 9276}, {2648, 6512, 3897},
}

main :: proc() {
	fmt.println("<table>")
	fmt.println("<tr><th></th><th>X</th><th>Y</th><th>Z</th></tr>")
	for row, i in DATA {
		fmt.printfln("<tr><td style=\"font-weight: bold;\">%d</td><td>%d</td><td>%d</td><td>%d</td></tr>",
			i + 1, row[0], row[1], row[2])
	}
	fmt.println("</table>")
}
