// Rosetta Code: Total circles area - https://rosettacode.org/wiki/Total_circles_area
// Transliterated from main_py.py (the Rosetta Code V solution uses a different method and prints a different result, so it cannot give the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Float output follows D74: the bounding box and each area estimate are rounded to 14 significant digits (fmt, through the C library's snprintf).
#include <stdio.h>

fn C.snprintf(&char, usize, &char, ...voidptr) int

struct Circle {
	x f64
	y f64
	r f64
}

// 14 significant digits (D74): the C library's "%.14g" rounds an exact tie to the even digit (strsci rounds it up); ".0" on a whole number
fn fmt(x f64) string {
	mut buf := [64]u8{}
	mut s := ''
	unsafe {
		C.snprintf(&char(&buf[0]), 64, c'%.14g', x)
		s = cstring_to_vstring(&char(&buf[0]))
	}
	if !s.contains('.') && !s.contains('e') {
		return s + '.0'
	}
	return s
}

// "%.4f" through the C library as well
fn fixed4(x f64) string {
	mut buf := [64]u8{}
	mut s := ''
	unsafe {
		C.snprintf(&char(&buf[0]), 64, c'%.4f', x)
		s = cstring_to_vstring(&char(&buf[0]))
	}
	return s
}

// Van der Corput sequence, term n in the given base
fn vdc(n0 i64, base int) f64 {
	mut n := n0
	mut v := 0.0
	mut denom := 1.0
	for n > 0 {
		denom *= f64(base)
		rem := n % base
		n /= base
		v += f64(rem) / denom
	}
	return v
}

fn bounding_box(cs []Circle) (f64, f64, f64, f64) {
	mut minx := 1e300
	mut maxx := -1e300
	mut miny := 1e300
	mut maxy := -1e300
	for c in cs {
		if c.x - c.r < minx {
			minx = c.x - c.r
		}
		if c.x + c.r > maxx {
			maxx = c.x + c.r
		}
		if c.y - c.r < miny {
			miny = c.y - c.r
		}
		if c.y + c.r > maxy {
			maxy = c.y + c.r
		}
	}
	return minx, maxx, miny, maxy
}

fn circle_is_in_circle(c1 Circle, c2 Circle) bool {
	dx := c2.x - c1.x
	dy := c2.y - c1.y
	return dx * dx + dy * dy <= (c1.r - c2.r) * (c1.r - c2.r)
}

fn remove_covered_circles(mut cs []Circle) {
	mut i := 0
	for i < cs.len {
		mut j := cs.len - 1
		for j > i {
			if circle_is_in_circle(cs[i], cs[j]) {
				cs.delete(j)
			}
			j--
		}
		i++
	}
}

fn main() {
	mut circles := [
		Circle{1.6417233788, 1.6121789534, 0.0848270516},
		Circle{-1.4944608174, 1.2077959613, 1.1039549836},
		Circle{0.6110294452, -0.6907087527, 0.9089162485},
		Circle{0.3844862411, 0.2923344616, 0.2375743054},
		Circle{-0.2495892950, -0.3832854473, 1.0845181219},
		Circle{1.7813504266, 1.6178237031, 0.8162655711},
		Circle{-0.1985249206, -0.8343333301, 0.0538864941},
		Circle{-1.7011985145, -0.1263820964, 0.4776976918},
		Circle{-0.4319462812, 1.4104420482, 0.7886291537},
		Circle{0.2178372997, -0.9499557344, 0.0357871187},
		Circle{-0.6294854565, -1.3078893852, 0.7653357688},
		Circle{1.7952608455, 0.6281269104, 0.2727652452},
		Circle{1.4168575317, 1.0683357171, 1.1016025378},
		Circle{1.4637371396, 0.9463877418, 1.1846214562},
		Circle{-0.5263668798, 1.7315156631, 1.4428514068},
		Circle{-1.2197352481, 0.9144146579, 1.0727263474},
		Circle{-0.1389358881, 0.1092805780, 0.7350208828},
		Circle{1.5293954595, 0.0030278255, 1.2472867347},
		Circle{-0.5258728625, 1.3782633069, 1.3495508831},
		Circle{-0.1403562064, 0.2437382535, 1.3804956588},
		Circle{0.8055826339, -0.0482092025, 0.3327165165},
		Circle{-0.6311979224, 0.7184578971, 0.2491045282},
		Circle{1.4685857879, -0.8347049536, 1.3670667538},
		Circle{-0.6855727502, 1.6465021616, 1.0593087096},
		Circle{0.0152957411, 0.0638919221, 0.9771215985}
	]
	circles.sort(a.r > b.r)

	println('Originally ${circles.len} circles')
	mut minx, mut maxx, mut miny, mut maxy := bounding_box(circles)
	println('Bounding box: (${fmt(minx)}, ${fmt(maxx)}, ${fmt(miny)}, ${fmt(maxy)})')
	remove_covered_circles(mut circles)
	println('  down to ${circles.len}  due to some being wholly covered by others')

	minx, maxx, miny, maxy = bounding_box(circles)
	mut circles2 := []Circle{}
	for c in circles {
		circles2 << Circle{c.x - minx, c.y - miny, c.r * c.r}
	}
	scalex := maxx - minx
	scaley := maxy - miny
	mut pcount := i64(0)
	mut inside := i64(0)
	mut last := ''

	for {
		pcount++
		px := vdc(pcount - 1, 2) * scalex
		py := vdc(pcount - 1, 3) * scaley
		for c in circles2 {
			dx := px - c.x
			dy := py - c.y
			if dx * dx + dy * dy <= c.r {
				inside++
				break
			}
		}
		if pcount % 100000 == 0 {
			area := (f64(inside) / f64(pcount)) * scalex * scaley
			println('Points: ${pcount:8}, Area estimate: ${fmt(area)}')
			cur := fixed4(area)
			if cur == last {
				break
			}
			last = cur
		}
	}

	println('The value has settled to ${last}')
}
