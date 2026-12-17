// Rosetta Code: Classes - https://rosettacode.org/wiki/Classes
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Odin has no classes: a struct with procedures that take it as their first argument plays the part.
package main

import "core:fmt"

MyClass :: struct {
	variable: int,
}

my_class_new :: proc() -> MyClass {
	return MyClass{variable = 0}
}

my_class_some_method :: proc(self: ^MyClass) {
	self.variable = 1
}

// The shared second class: a population counter, a name, a gender and an age.
my_other_class_count := 0 // Population of MyOtherClass objects

MyOtherClass :: struct {
	name, gender, age: string,
}

my_other_class_new :: proc(name: string, gender := "Male", age := "-") -> MyOtherClass {
	my_other_class_count += 1
	return MyOtherClass{name, gender, age}
}

main :: proc() {
	obj := my_class_new()
	my_class_some_method(&obj)

	person1 := my_other_class_new("John")
	fmt.printf("Name: %s\tGender: %s\tAge: %s\n", person1.name, person1.gender, person1.age)
	fmt.println()

	person2 := my_other_class_new("Jane", "Female", "23")
	fmt.printf("Name: %s\tGender: %s\tAge: %s\n", person2.name, person2.gender, person2.age)
}
