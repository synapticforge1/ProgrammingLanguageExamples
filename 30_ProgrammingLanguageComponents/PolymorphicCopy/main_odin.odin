// Rosetta Code: Polymorphic copy - https://rosettacode.org/wiki/Polymorphic_copy
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Odin has no classes: T, S1 and S2 are one struct whose first field points to a table with the class name and its
// speak procedure, and clone copies the whole struct, so the copy keeps the same table and so the same class.
package main

import "core:fmt"

VTable :: struct {
	name:  string,
	speak: proc(o: ^Obj),
}

Obj :: struct {
	vt:      ^VTable,
	myValue: string,
}

t_speak :: proc(o: ^Obj) {
	fmt.println(o.vt.name, "Hello", o.myValue)
}

s1_speak :: proc(o: ^Obj) {
	fmt.println(o.vt.name, "Meow", o.myValue)
}

s2_speak :: proc(o: ^Obj) {
	fmt.println(o.vt.name, "Woof", o.myValue)
}

t_vt := VTable{"T", t_speak}
s1_vt := VTable{"S1", s1_speak}
s2_vt := VTable{"S2", s2_speak}

new_obj :: proc(vt: ^VTable) -> ^Obj {
	o := new(Obj)
	o.vt = vt
	o.myValue = "I'm a T."
	return o
}

clone :: proc(o: ^Obj) -> ^Obj {
	c := new(Obj)
	c^ = o^
	return c
}

main :: proc() {
	fmt.println("creating initial objects of types S1, S2, and T")
	a := new_obj(&s1_vt)
	a.myValue = "Green"
	a.vt.speak(a)

	b := new_obj(&s2_vt)
	b.myValue = "Blue"
	b.vt.speak(b)

	u := new_obj(&t_vt)
	u.myValue = "Purple"
	u.vt.speak(u)

	fmt.println("Making copy of a as u, colors and types should match")
	free(u)
	u = clone(a)
	u.vt.speak(u)
	a.vt.speak(a)
	fmt.println("Assigning new color to u, A's color should be unchanged.")
	u.myValue = "Orange"
	u.vt.speak(u)
	a.vt.speak(a)

	fmt.println("Assigning u to reference same object as b, colors and types should match")
	free(u)
	u = b
	u.vt.speak(u)
	b.vt.speak(b)
	fmt.println("Assigning new color to u. Since u,b references same object b's color changes as well")
	u.myValue = "Yellow"
	u.vt.speak(u)
	b.vt.speak(b)
	free(a)
	free(b)
}
