// Rosetta Code: XML/XPath - https://rosettacode.org/wiki/XML/XPath
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// V's encoding.xml has no XPath, so the three queries are tag searches over the parsed tree.
import encoding.xml

fn main() {
	doc := xml.XMLDocument.from_file('rsc/test3.xml')!

	// //item[1]: the first item
	items := doc.get_elements_by_tag('item')
	first := items[0]
	println('For the first item :  upc = ${first.attributes['upc']} and stock = ${first.attributes['stock']}')

	// //price/text()
	print('\nThe prices of each item are : ')
	for price in doc.get_elements_by_tag('price') {
		print('${text_of(price)}  ')
	}
	println('')

	// //name
	println('\nThe names of each item are as follows :')
	for name in doc.get_elements_by_tag('name') {
		println('  ${text_of(name)}')
	}
}

fn text_of(node xml.XMLNode) string {
	mut s := ''
	for child in node.children {
		if child is string {
			s += child
		}
	}
	return s
}
