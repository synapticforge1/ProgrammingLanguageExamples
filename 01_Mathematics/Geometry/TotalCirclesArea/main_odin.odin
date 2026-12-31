// Rosetta Code: Total circles area - https://rosettacode.org/wiki/Total_circles_area
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Float output follows D74: the bounding box and each area estimate are rounded to 14 significant digits (fmt14).
package main

import "core:fmt"
import "core:strconv"
import "core:strings"

Circle :: struct {
	x, y, r: f64,
}

// 14 significant digits (D74): scientific text with 13 digits after the point, read back;
// %v prints the shortest form, and a whole number gets ".0"
fmt14 :: proc(x: f64) -> string {
	v, _ := strconv.parse_f64(fmt.tprintf("%.13e", x))
	s := fmt.tprintf("%v", v)
	if !strings.contains(s, ".") && !strings.contains(s, "e") {
		return fmt.tprintf("%s.0", s)
	}
	return s
}

// Van der Corput sequence, term n in the given base
vdc :: proc(n0: int, base: int) -> f64 {
	n := n0
	v := 0.0
	denom := 1.0
	for n > 0 {
		denom *= f64(base)
		rem := n % base
		n /= base
		v += f64(rem) / denom
	}
	return v
}

bounding_box :: proc(cs: []Circle) -> (minx, maxx, miny, maxy: f64) {
	minx, maxx, miny, maxy = 1e300, -1e300, 1e300, -1e300
	for c in cs {
		minx = min(minx, c.x - c.r)
		maxx = max(maxx, c.x + c.r)
		miny = min(miny, c.y - c.r)
		maxy = max(maxy, c.y + c.r)
	}
	return
}

circle_is_in_circle :: proc(c1, c2: Circle) -> bool {
	dx := c2.x - c1.x
	dy := c2.y - c1.y
	return dx * dx + dy * dy <= (c1.r - c2.r) * (c1.r - c2.r)
}

remove_covered_circles :: proc(cs: ^[dynamic]Circle) {
	for i := 0; i < len(cs); i += 1 {
		for j := len(cs) - 1; j > i; j -= 1 {
			if circle_is_in_circle(cs[i], cs[j]) {
				ordered_remove(cs, j)
			}
		}
	}
}

main :: proc() {
	circles := make([dynamic]Circle)
	data := [?]Circle{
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
	append(&circles, ..data[:])
	// insertion sort, largest radius first (stable)
	for i := 1; i < len(circles); i += 1 {
		key := circles[i]
		j := i - 1
		for j >= 0 && circles[j].r < key.r {
			circles[j + 1] = circles[j]
			j -= 1
		}
		circles[j + 1] = key
	}

	fmt.printfln("Originally %d circles", len(circles))
	minx, maxx, miny, maxy := bounding_box(circles[:])
	fmt.printfln("Bounding box: (%s, %s, %s, %s)", fmt14(minx), fmt14(maxx), fmt14(miny), fmt14(maxy))
	remove_covered_circles(&circles)
	fmt.printfln("  down to %d  due to some being wholly covered by others", len(circles))

	minx, maxx, miny, maxy = bounding_box(circles[:])
	circles2 := make([dynamic]Circle)
	for c in circles {
		append(&circles2, Circle{c.x - minx, c.y - miny, c.r * c.r})
	}
	scalex := maxx - minx
	scaley := maxy - miny
	pcount := 0
	inside := 0
	last := ""

	for {
		pcount += 1
		px := vdc(pcount - 1, 2) * scalex
		py := vdc(pcount - 1, 3) * scaley
		for c in circles2 {
			dx := px - c.x
			dy := py - c.y
			if dx * dx + dy * dy <= c.r {
				inside += 1
				break
			}
		}
		if pcount % 100000 == 0 {
			area := (f64(inside) / f64(pcount)) * scalex * scaley
			fmt.printfln("Points: %8d, Area estimate: %s", pcount, fmt14(area))
			cur := fmt.aprintf("%.4f", area)
			if cur == last {
				break
			}
			last = cur
		}
	}

	fmt.printfln("The value has settled to %s", last)
}
