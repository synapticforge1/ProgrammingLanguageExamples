// Rosetta Code: Plot coordinate pairs - https://rosettacode.org/wiki/Plot_coordinate_pairs
// Adapted from the Rosetta Code Go solution (GFDL 1.3), updated to write an SVG file instead of driving gnuplot (D16). See ATTRIBUTION.md.
package main

import (
	"fmt"
	"log"
	"os"
	"strings"
)

var (
	x = []int{0, 1, 2, 3, 4, 5, 6, 7, 8, 9}
	// y in tenths: 2.7, 2.8, 31.4, 38.1, 58.0, 76.2, 100.5, 130.0, 149.3, 180.0
	y10 = []int{27, 28, 314, 381, 580, 762, 1005, 1300, 1493, 1800}
)

func plot(path string) error {
	var b strings.Builder
	b.WriteString("<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"400\" height=\"300\" viewBox=\"0 0 400 300\">\n")
	b.WriteString("<rect width=\"400\" height=\"300\" fill=\"white\"/>\n")
	b.WriteString("<line x1=\"40\" y1=\"260\" x2=\"380\" y2=\"260\" stroke=\"black\"/>\n")
	b.WriteString("<line x1=\"40\" y1=\"260\" x2=\"40\" y2=\"20\" stroke=\"black\"/>\n")
	for _, xi := range x {
		fmt.Fprintf(&b, "<text x=\"%d\" y=\"276\" font-size=\"11\" text-anchor=\"middle\">%d</text>\n", 40+36*xi, xi)
	}
	for v := 0; v <= 200; v += 50 {
		fmt.Fprintf(&b, "<text x=\"34\" y=\"%d\" font-size=\"11\" text-anchor=\"end\">%d</text>\n", 260-v*12/10+4, v)
	}
	pts := make([]string, len(x))
	for i, xi := range x {
		pts[i] = fmt.Sprintf("%d,%d", 40+36*xi, 260-(y10[i]*12+50)/100)
	}
	fmt.Fprintf(&b, "<polyline fill=\"none\" stroke=\"blue\" points=\"%s\"/>\n", strings.Join(pts, " "))
	for i, xi := range x {
		fmt.Fprintf(&b, "<circle cx=\"%d\" cy=\"%d\" r=\"3\" fill=\"red\"/>\n", 40+36*xi, 260-(y10[i]*12+50)/100)
	}
	b.WriteString("</svg>\n")
	return os.WriteFile(path, []byte(b.String()), 0o644)
}

func main() {
	if err := plot("plot.svg"); err != nil {
		log.Fatal(err)
	}
	fmt.Printf("Wrote plot.svg with %d points\n", len(x))
}
