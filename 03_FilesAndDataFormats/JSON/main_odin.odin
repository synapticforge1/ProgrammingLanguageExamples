// Rosetta Code: JSON - https://rosettacode.org/wiki/JSON
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:encoding/json"
import "core:fmt"

Sample :: struct {
	blue:  []int,
	ocean: string,
}

main :: proc() {
	// Serialize a new data structure (struct fields are written in declaration order).
	sample := Sample{blue = []int{1, 2}, ocean = "water"}
	text, merr := json.marshal(sample)
	if merr != nil {
		fmt.eprintln("marshal failed:", merr)
		return
	}
	fmt.println(string(text))

	// Load a JSON string into a json.Value tree.
	data, perr := json.parse(transmute([]u8)string(`{ "foo": 1, "bar": [10, "apples"] }`), parse_integers = true)
	if perr != nil {
		fmt.eprintln("parse failed:", perr)
		return
	}
	obj := data.(json.Object)
	fmt.printfln("foo = %d", obj["foo"].(json.Integer))
	bar, berr := json.marshal(obj["bar"])
	if berr != nil {
		fmt.eprintln("marshal failed:", berr)
		return
	}
	fmt.printfln("bar = %s", string(bar))
}
