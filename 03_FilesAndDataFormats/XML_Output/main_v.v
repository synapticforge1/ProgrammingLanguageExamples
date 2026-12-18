// Rosetta Code: XML/Output - https://rosettacode.org/wiki/XML/Output
// Transliterated from main_go.go (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// V's encoding.xml pretty printer puts text on its own line, so the elements are written by hand and only
// xml.escape_text does the entity substitution (& < > in text; " as well in attribute values).
import encoding.xml

fn characters_to_xml(names []string, remarks []string) string {
	text_entities := {
		'&': 'amp'
		'<': 'lt'
		'>': 'gt'
	}
	attribute_entities := {
		'&': 'amp'
		'<': 'lt'
		'>': 'gt'
		'"': 'quot'
	}
	mut out := '<CharacterRemarks>\n'
	for i, name in names {
		out += '    <Character name="' + xml.escape_text(name, reverse_entities: attribute_entities) +
			'">' + xml.escape_text(remarks[i], reverse_entities: text_entities) + '</Character>\n'
	}
	return out + '</CharacterRemarks>'
}

fn main() {
	names := ['April', "Tam O'Shanter", 'Emily']
	remarks := ["Bubbly: I'm > Tam and <= Emily", 'Burns: "When chapman billies leave the street ..."',
		'Short & shrift']
	println(characters_to_xml(names, remarks))
}
