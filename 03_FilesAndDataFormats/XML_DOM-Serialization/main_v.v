// Rosetta Code: XML/DOM serialization - https://rosettacode.org/wiki/XML/DOM_serialization
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The DOM is encoding.xml's XMLNode; its pretty_str puts text on a line of its own, so a short writer keeps
// text-only elements on one line like Python's minidom.
import encoding.xml

fn write_node(node xml.XMLNode, depth int) {
	pad := '    '.repeat(depth)
	mut only_text := true
	for child in node.children {
		if child is xml.XMLNode {
			only_text = false
		}
	}
	if only_text {
		mut text := ''
		for child in node.children {
			if child is string {
				text += child
			}
		}
		println('${pad}<${node.name}>${text}</${node.name}>')
		return
	}
	println('${pad}<${node.name}>')
	for child in node.children {
		if child is xml.XMLNode {
			write_node(child, depth + 1)
		}
	}
	println('${pad}</${node.name}>')
}

fn main() {
	element := xml.XMLNode{
		name: 'element'
		children: [xml.XMLNodeContents('Some text here')]
	}
	root := xml.XMLNode{
		name: 'root'
		children: [xml.XMLNodeContents(element)]
	}
	// the task shows <?xml version="1.0" ?>, so print the declaration ourselves
	println('<?xml version="1.0" ?>')
	write_node(root, 0)
}
