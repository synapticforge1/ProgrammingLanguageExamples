// Rosetta Code: XML/XPath - https://rosettacode.org/wiki/XML/XPath
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// core:encoding/xml parses the file; find_all walks the tree like the XPath //tag.
package main

import "core:fmt"
import "core:encoding/xml"
import "core:strings"

// Every element called `tag`, in document order.
find_all :: proc(doc: ^xml.Document, id: xml.Element_ID, tag: string, out: ^[dynamic]xml.Element_ID) {
	el := doc.elements[id]
	if el.ident == tag {
		append(out, id)
	}
	for v in el.value {
		if child, ok := v.(xml.Element_ID); ok {
			find_all(doc, child, tag, out)
		}
	}
}

// The text of a leaf element.
text_of :: proc(doc: ^xml.Document, id: xml.Element_ID) -> string {
	sb := strings.builder_make()
	for v in doc.elements[id].value {
		if s, ok := v.(string); ok {
			strings.write_string(&sb, s)
		}
	}
	return strings.to_string(sb)
}

attribute :: proc(doc: ^xml.Document, id: xml.Element_ID, key: string) -> string {
	val, _ := xml.find_attribute_val_by_key(doc, id, key)
	return val
}

main :: proc() {
	doc, err := xml.load_from_file("rsc/test3.xml")
	if err != nil {
		fmt.println("Could not parse rsc/test3.xml")
		return
	}
	defer xml.destroy(doc)

	// //item[1]: the first item
	items: [dynamic]xml.Element_ID
	find_all(doc, 0, "item", &items)
	fmt.printfln("For the first item :  upc = %s and stock = %s", attribute(doc, items[0], "upc"), attribute(doc, items[0], "stock"))

	// //price/text()
	prices: [dynamic]xml.Element_ID
	find_all(doc, 0, "price", &prices)
	fmt.print("\nThe prices of each item are : ")
	for p in prices {
		fmt.printf("%s  ", text_of(doc, p))
	}
	fmt.println()

	// //name
	names: [dynamic]xml.Element_ID
	find_all(doc, 0, "name", &names)
	fmt.println("\nThe names of each item are as follows :")
	for n in names {
		fmt.printfln("  %s", text_of(doc, n))
	}
}
