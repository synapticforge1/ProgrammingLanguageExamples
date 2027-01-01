// Rosetta Code: Reflection/List properties - https://rosettacode.org/wiki/Reflection/List_properties
// Transliterated from main_kt.kt (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Odin has structs, not classes: Example inherits Base with `using`, and has no properties or getters, so prop3 and
// prop4 are plain fields here. core:reflect lists the fields at run time, in declaration order.
// Changed (D102): the list is sorted by name, as in the other languages.
package main

import "core:fmt"
import "core:reflect"
import "core:slice"

Base :: struct {
	base_prop:      string,
	protected_prop: string,
}

Example :: struct {
	using base:   Base,
	prop1:        string,
	prop2:        int,
	private_prop: string,
	prop3:        string,
	prop4:        string,
}

lines: [dynamic]string

list :: proc(v: any) {
	for field in reflect.struct_fields_zipped(v.id) {
		value := reflect.struct_field_value(v, field)
		if .Using in field.flags {
			list(value)
		} else {
			append(&lines, fmt.aprintf("%-13s -> %v", field.name, value))
		}
	}
}

main :: proc() {
	example := Example {
		base_prop      = "inherited public value",
		protected_prop = "inherited protected value",
		prop1          = "abc",
		prop2          = 1,
		private_prop   = "private value",
		prop3          = "property without backing field",
		prop4          = "delegated value",
	}
	list(example)
	slice.sort(lines[:])
	for line in lines do fmt.println(line)
}
