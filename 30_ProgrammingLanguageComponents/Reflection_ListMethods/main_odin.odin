// Rosetta Code: Reflection/List methods - https://rosettacode.org/wiki/Reflection/List_methods
// Transliterated from main_kt.kt (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Odin has no classes or methods and no run-time reflection of procedures (D73): a procedure that takes the struct plays a
// method, and the program keeps its own method table (name, visibility, procedure) and lists it sorted by name.
package main

import "core:fmt"
import "core:slice"

MySuperClass :: struct {}
MyClass :: struct { using super: MySuperClass }

mySuperClassMethod :: proc(c: ^MySuperClass) {}
myPublicMethod :: proc(c: ^MyClass) {}
myInternalMethod :: proc(c: ^MyClass) {}
@(private) myProtectedMethod :: proc(c: ^MyClass) {}
@(private = "file") myPrivateMethod :: proc(c: ^MyClass) {}

Method :: struct {
	name:       string,
	visibility: string,
	call:       proc(c: ^MyClass),
}

main :: proc() {
	methods := []Method{
		{"mySuperClassMethod", "public", proc(c: ^MyClass) { mySuperClassMethod(&c.super) }},
		{"myPublicMethod", "public", myPublicMethod},
		{"myInternalMethod", "public", myInternalMethod},
		{"myProtectedMethod", "package", myProtectedMethod},
		{"myPrivateMethod", "file", myPrivateMethod},
	}
	slice.sort_by(methods, proc(a, b: Method) -> bool { return a.name < b.name })
	fmt.println("List of methods declared in MyClass and its superclasses:\n")
	for m in methods {
		fmt.printf("%s, %s\n", m.name, m.visibility)
	}
}
