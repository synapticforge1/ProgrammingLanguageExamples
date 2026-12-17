// Rosetta Code: Polymorphism - https://rosettacode.org/wiki/Polymorphism
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Odin has no classes: a Circle embeds its Point with using, and each object holds a pointer to its print procedure.
package main

import "core:fmt"

Point :: struct {
	print: proc(p: ^Point), // virtual
	x, y:  f64,
}

Circle :: struct {
	using point: Point,
	r:           f64,
}

print_point :: proc(p: ^Point) {
	fmt.printfln("<Point x: %.6f y: %.6f>", p.x, p.y)
}

print_circle :: proc(p: ^Point) {
	c := cast(^Circle)p
	fmt.printfln("<Circle x: %.6f y: %.6f radius: %.6f>", c.x, c.y, c.r)
}

new_point :: proc(x, y: f64) -> Point {
	return Point{print = print_point, x = x, y = y}
}

new_circle :: proc(x, y, r: f64) -> Circle {
	return Circle{point = Point{print = print_circle, x = x, y = y}, r = r}
}

main :: proc() {
	p0 := new_point(0, 0)
	p1 := new_point(3, 4)
	p2 := new_point(0, 4)
	p3 := new_point(3, 0)
	c0 := new_circle(0, 0, 1)
	c1 := new_circle(3, 4, 1)
	c2 := new_circle(3, 4, 7)
	c3 := new_circle(0, 0, 10)
	c4 := new_circle(127, 0, 1)
	list := [9]^Point{&p0, &p1, &p2, &p3, &c0.point, &c1.point, &c2.point, &c3.point, &c4.point}
	for q in list {
		q.print(q)
	}

	p := new_point(1.25, 3.87)
	p.print(&p)
	p.x = 10.81
	p.print(&p)
	c := new_circle(p.x, p.y, 21.4)
	c.print(&c)
	c.x = 1.0
	c.print(&c)
}
