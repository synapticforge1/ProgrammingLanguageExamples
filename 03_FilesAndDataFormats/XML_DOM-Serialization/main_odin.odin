// Rosetta Code: XML/DOM serialization - https://rosettacode.org/wiki/XML/DOM_serialization
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Odin's core library has no XML writer, so a small hand-written DOM and serializer are used.
package main

import "core:fmt"
import "core:strings"

// A minimal DOM: an element has a name, text and child elements.
Node :: struct {
	name:     string,
	text:     string,
	children: [dynamic]^Node,
}

new_node :: proc(name: string, text: string = "") -> ^Node {
	n := new(Node)
	n.name = name
	n.text = text
	return n
}

// Pretty-print like Python's minidom: text-only elements stay on one line.
serialize :: proc(n: ^Node, depth: int) {
	pad := strings.repeat(" ", 4 * depth)
	defer delete(pad)
	if len(n.children) == 0 {
		fmt.printfln("%s<%s>%s</%s>", pad, n.name, n.text, n.name)
		return
	}
	fmt.printfln("%s<%s>", pad, n.name)
	for c in n.children {
		serialize(c, depth + 1)
	}
	fmt.printfln("%s</%s>", pad, n.name)
}

main :: proc() {
	root := new_node("root")
	append(&root.children, new_node("element", "Some text here"))

	fmt.println(`<?xml version="1.0" ?>`)
	serialize(root, 0)
}
