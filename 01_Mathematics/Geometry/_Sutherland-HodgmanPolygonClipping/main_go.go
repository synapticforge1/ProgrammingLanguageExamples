// Rosetta Code: Sutherland-Hodgman polygon clipping - https://rosettacode.org/wiki/Sutherland-Hodgman_polygon_clipping
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data and output: float64 instead of float32, vertices rounded to 14 significant digits (D74), and plot.svg written (D16). See ATTRIBUTION.md.
package main

import (
    "fmt"
    "math"
    "os"
    "strconv"
    "strings"
)

type point struct {
    x, y float64
}

var subjectPolygon = []point{{50, 150}, {200, 50}, {350, 150}, {350, 300},
    {250, 300}, {200, 250}, {150, 350}, {100, 250}, {100, 200}}

var clipPolygon = []point{{100, 100}, {300, 100}, {300, 300}, {100, 300}}

// 14 significant digits (an exact tie goes to the even digit), shortest form, ".0" on whole numbers
func f14(x float64) string {
    v, _ := strconv.ParseFloat(strconv.FormatFloat(x, 'e', 13, 64), 64)
    s := strconv.FormatFloat(v, 'f', -1, 64)
    if !strings.Contains(s, ".") {
        s += ".0"
    }
    return s
}

// hundredths as an integer, so every language writes the same text: 116.67
func svgPath(pts []point) string {
    var sb strings.Builder
    for i, p := range pts {
        x, y := int64(math.Floor(p.x*100+0.5)), int64(math.Floor(p.y*100+0.5))
        c := "L"
        if i == 0 {
            c = "M"
        }
        fmt.Fprintf(&sb, "%s %d.%02d %d.%02d ", c, x/100, x%100, y/100, y%100)
    }
    return sb.String() + "Z"
}

func main() {
    var cp1, cp2, s, e point
    inside := func(p point) bool {
        return (cp2.x-cp1.x)*(p.y-cp1.y) > (cp2.y-cp1.y)*(p.x-cp1.x)
    }
    intersection := func() (p point) {
        dcx, dcy := cp1.x-cp2.x, cp1.y-cp2.y
        dpx, dpy := s.x-e.x, s.y-e.y
        n1 := cp1.x*cp2.y - cp1.y*cp2.x
        n2 := s.x*e.y - s.y*e.x
        n3 := 1 / (dcx*dpy - dcy*dpx)
        p.x = (n1*dpx - n2*dcx) * n3
        p.y = (n1*dpy - n2*dcy) * n3
        return
    }
    outputList := subjectPolygon
    cp1 = clipPolygon[len(clipPolygon)-1]
    for _, cp2 = range clipPolygon { // WP clipEdge is cp1,cp2 here
        inputList := outputList
        outputList = nil
        s = inputList[len(inputList)-1]
        for _, e = range inputList {
            if inside(e) {
                if !inside(s) {
                    outputList = append(outputList, intersection())
                }
                outputList = append(outputList, e)
            } else if inside(s) {
                outputList = append(outputList, intersection())
            }
            s = e
        }
        cp1 = cp2
    }
    fmt.Println("Clipped polygon:")
    for _, p := range outputList {
        fmt.Printf("(%s, %s)\n", f14(p.x), f14(p.y))
    }
    svg := "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"400\" height=\"400\" viewBox=\"0 0 400 400\">\n" +
        "<rect width=\"400\" height=\"400\" fill=\"white\"/>\n" +
        "<path d=\"" + svgPath(subjectPolygon) + "\" fill=\"none\" stroke=\"blue\" stroke-width=\"2\"/>\n" +
        "<path d=\"" + svgPath(clipPolygon) + "\" fill=\"none\" stroke=\"red\" stroke-width=\"2\"/>\n" +
        "<path d=\"" + svgPath(outputList) + "\" fill=\"green\" fill-opacity=\"0.4\" stroke=\"green\" stroke-width=\"1\"/>\n" +
        "</svg>\n"
    os.WriteFile("plot.svg", []byte(svg), 0644)
    fmt.Println("Wrote plot.svg")
}
