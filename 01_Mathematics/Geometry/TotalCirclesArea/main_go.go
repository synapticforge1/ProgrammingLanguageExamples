// Rosetta Code: Total circles area - https://rosettacode.org/wiki/Total_circles_area
// Transliterated from main_py.py (the Rosetta Code Go solution uses a different method and prints a different result, so it cannot give the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Float output follows D74: the bounding box and each area estimate are rounded to 14 significant digits (f14).
package main

import (
	"fmt"
	"sort"
	"strconv"
	"strings"
)

type Circle struct{ x, y, r float64 }

// 14 significant digits (an exact tie goes to the even digit), shortest form, ".0" on whole numbers
func f14(x float64) string {
	v, _ := strconv.ParseFloat(strconv.FormatFloat(x, 'e', 13, 64), 64)
	s := strconv.FormatFloat(v, 'f', -1, 64)
	if !strings.Contains(s, ".") {
		s += ".0"
	}
	return s
}

// Van der Corput sequence, term n in the given base
func vdc(n int, base int) float64 {
	v, denom := 0.0, 1.0
	for n > 0 {
		denom *= float64(base)
		rem := n % base
		n /= base
		v += float64(rem) / denom
	}
	return v
}

func boundingBox(cs []Circle) (minx, maxx, miny, maxy float64) {
	minx, maxx, miny, maxy = 1e300, -1e300, 1e300, -1e300
	for _, c := range cs {
		minx = min(minx, c.x-c.r)
		maxx = max(maxx, c.x+c.r)
		miny = min(miny, c.y-c.r)
		maxy = max(maxy, c.y+c.r)
	}
	return
}

func circleIsInCircle(c1, c2 Circle) bool {
	dx := c2.x - c1.x
	dy := c2.y - c1.y
	return dx*dx+dy*dy <= (c1.r-c2.r)*(c1.r-c2.r)
}

func removeCoveredCircles(cs []Circle) []Circle {
	for i := 0; i < len(cs); i++ {
		for j := len(cs) - 1; j > i; j-- {
			if circleIsInCircle(cs[i], cs[j]) {
				cs = append(cs[:j], cs[j+1:]...)
			}
		}
	}
	return cs
}

func main() {
	circles := []Circle{
		{1.6417233788, 1.6121789534, 0.0848270516},
		{-1.4944608174, 1.2077959613, 1.1039549836},
		{0.6110294452, -0.6907087527, 0.9089162485},
		{0.3844862411, 0.2923344616, 0.2375743054},
		{-0.2495892950, -0.3832854473, 1.0845181219},
		{1.7813504266, 1.6178237031, 0.8162655711},
		{-0.1985249206, -0.8343333301, 0.0538864941},
		{-1.7011985145, -0.1263820964, 0.4776976918},
		{-0.4319462812, 1.4104420482, 0.7886291537},
		{0.2178372997, -0.9499557344, 0.0357871187},
		{-0.6294854565, -1.3078893852, 0.7653357688},
		{1.7952608455, 0.6281269104, 0.2727652452},
		{1.4168575317, 1.0683357171, 1.1016025378},
		{1.4637371396, 0.9463877418, 1.1846214562},
		{-0.5263668798, 1.7315156631, 1.4428514068},
		{-1.2197352481, 0.9144146579, 1.0727263474},
		{-0.1389358881, 0.1092805780, 0.7350208828},
		{1.5293954595, 0.0030278255, 1.2472867347},
		{-0.5258728625, 1.3782633069, 1.3495508831},
		{-0.1403562064, 0.2437382535, 1.3804956588},
		{0.8055826339, -0.0482092025, 0.3327165165},
		{-0.6311979224, 0.7184578971, 0.2491045282},
		{1.4685857879, -0.8347049536, 1.3670667538},
		{-0.6855727502, 1.6465021616, 1.0593087096},
		{0.0152957411, 0.0638919221, 0.9771215985},
	}
	sort.SliceStable(circles, func(a, b int) bool { return circles[a].r > circles[b].r })

	fmt.Printf("Originally %d circles\n", len(circles))
	minx, maxx, miny, maxy := boundingBox(circles)
	fmt.Printf("Bounding box: (%s, %s, %s, %s)\n", f14(minx), f14(maxx), f14(miny), f14(maxy))
	circles = removeCoveredCircles(circles)
	fmt.Printf("  down to %d  due to some being wholly covered by others\n", len(circles))

	minx, maxx, miny, maxy = boundingBox(circles)
	circles2 := make([]Circle, len(circles))
	for i, c := range circles {
		circles2[i] = Circle{c.x - minx, c.y - miny, c.r * c.r}
	}
	scalex, scaley := maxx-minx, maxy-miny
	pcount, inside, last := 0, 0, ""

	for {
		pcount++
		px := vdc(pcount-1, 2) * scalex
		py := vdc(pcount-1, 3) * scaley
		for _, c := range circles2 {
			dx := px - c.x
			dy := py - c.y
			if dx*dx+dy*dy <= c.r {
				inside++
				break
			}
		}
		if pcount%100000 == 0 {
			area := (float64(inside) / float64(pcount)) * scalex * scaley
			fmt.Printf("Points: %8d, Area estimate: %s\n", pcount, f14(area))
			cur := fmt.Sprintf("%.4f", area)
			if cur == last {
				break
			}
			last = cur
		}
	}

	fmt.Printf("The value has settled to %s\n", last)
}
