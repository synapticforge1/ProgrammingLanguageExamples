// Rosetta Code: Plot coordinate pairs - https://rosettacode.org/wiki/Plot_coordinate_pairs
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"
import "core:strings"

x := [?]int{0, 1, 2, 3, 4, 5, 6, 7, 8, 9}
// y in tenths: 2.7, 2.8, 31.4, 38.1, 58.0, 76.2, 100.5, 130.0, 149.3, 180.0
y10 := [?]int{27, 28, 314, 381, 580, 762, 1005, 1300, 1493, 1800}

plot :: proc(path: string) -> bool {
	b: strings.Builder
	strings.builder_init(&b)
	defer strings.builder_destroy(&b)
	strings.write_string(&b, "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"400\" height=\"300\" viewBox=\"0 0 400 300\">\n")
	strings.write_string(&b, "<rect width=\"400\" height=\"300\" fill=\"white\"/>\n")
	strings.write_string(&b, "<line x1=\"40\" y1=\"260\" x2=\"380\" y2=\"260\" stroke=\"black\"/>\n")
	strings.write_string(&b, "<line x1=\"40\" y1=\"260\" x2=\"40\" y2=\"20\" stroke=\"black\"/>\n")
	for xi in x {
		fmt.sbprintf(&b, "<text x=\"%d\" y=\"276\" font-size=\"11\" text-anchor=\"middle\">%d</text>\n", 40 + 36 * xi, xi)
	}
	for v := 0; v <= 200; v += 50 {
		fmt.sbprintf(&b, "<text x=\"34\" y=\"%d\" font-size=\"11\" text-anchor=\"end\">%d</text>\n", 260 - v * 12 / 10 + 4, v)
	}
	strings.write_string(&b, "<polyline fill=\"none\" stroke=\"blue\" points=\"")
	for xi, i in x {
		if i > 0 {
			strings.write_string(&b, " ")
		}
		fmt.sbprintf(&b, "%d,%d", 40 + 36 * xi, 260 - (y10[i] * 12 + 50) / 100)
	}
	strings.write_string(&b, "\"/>\n")
	for xi, i in x {
		fmt.sbprintf(&b, "<circle cx=\"%d\" cy=\"%d\" r=\"3\" fill=\"red\"/>\n", 40 + 36 * xi, 260 - (y10[i] * 12 + 50) / 100)
	}
	strings.write_string(&b, "</svg>\n")
	return os.write_entire_file(path, transmute([]byte)strings.to_string(b)) == nil
}

main :: proc() {
	if !plot("plot.svg") {
		os.exit(1)
	}
	fmt.printf("Wrote plot.svg with %d points\n", len(x))
}
