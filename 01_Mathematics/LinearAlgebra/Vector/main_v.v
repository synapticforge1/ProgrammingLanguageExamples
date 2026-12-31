// Rosetta Code: Vector - https://rosettacode.org/wiki/Vector
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data and output format (the output of main_py.py, each value rounded to 14 significant digits, D74). See ATTRIBUTION.md.
import math

#include <stdio.h>

fn C.snprintf(&char, usize, &char, ...voidptr) int

struct Vec {
	x f64
	y f64
}

// each value rounded to 14 significant digits (D74): the C library's "%.14g" rounds an exact tie to the even digit (strsci rounds it up); ".0" on a whole number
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

fn (v Vec) str() string {
	return 'Vector(slope=${fmt(v.y / v.x)}, length=${fmt(v.len())})'
}

// the vector of the given slope and length, as main_py.py builds it
fn vec_from_slope(slope f64, length f64) Vec {
	angle := math.atan(slope)
	return Vec{length * math.sin(angle), length * math.cos(angle)}
}

fn (v Vec) add(o Vec) Vec {
	return Vec{v.x + o.x, v.y + o.y}
}

fn (v Vec) sub(o Vec) Vec {
	return Vec{v.x - o.x, v.y - o.y}
}

fn (v Vec) mul(s f64) Vec {
	return Vec{v.x * s, v.y * s}
}

fn (v Vec) div(s f64) Vec {
	return Vec{v.x / s, v.y / s}
}

fn (v Vec) len() f64 {
	return math.sqrt(v.x * v.x + v.y * v.y)
}

fn main() {
	v1 := vec_from_slope(1, 1)
	println('Pretty print:')
	println(v1)
	println('')
	println('Addition:')
	v2 := v1.add(v1)
	println(v2)
	println('')
	println('Subtraction:')
	println(v2.sub(v1))
	println('')
	println('Multiplication:')
	println(v1.mul(2))
	println('')
	println('Division:')
	println(v2.div(2))
}
