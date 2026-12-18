// Rosetta Code: XML/Input - https://rosettacode.org/wiki/XML/Input
// Transliterated from main_py.py (Rosetta Code has no V solution), using V's standard encoding.xml module (it leaves character references such as &#x00C9; undecoded in attribute values, so a small helper decodes them). Task text: GFDL 1.3. See ATTRIBUTION.md.
import encoding.xml

const xml_text = '
<Students>
    <Student Name="April" Gender="F" DateOfBirth="1989-01-02" />
    <Student Name="Bob" Gender="M"  DateOfBirth="1990-03-04" />
    <Student Name="Chad" Gender="M"  DateOfBirth="1991-05-06" />
    <Student Name="Dave" Gender="M"  DateOfBirth="1992-07-08">
        <Pet Type="dog" Name="Rover" />
    </Student>
    <Student DateOfBirth="1993-09-10" Gender="F" Name="&#x00C9;mily" />
</Students>
'

// xml.XMLDocument leaves character references such as &#x00C9; undecoded in attribute values: decode them here,
// then let xml.unescape_text handle the named entities.
fn decode_refs(s string) string {
	mut out := []rune{}
	runes := s.runes()
	mut i := 0
	for i < runes.len {
		if runes[i] == `&` && i + 1 < runes.len && runes[i + 1] == `#` {
			mut j := i + 2
			for j < runes.len && runes[j] != `;` {
				j++
			}
			ref := runes[i + 2..j].string()
			cp := if ref.starts_with("x") { int(ref[1..].parse_int(16, 32) or { 63 }) } else { int(ref.parse_int(10, 32) or { 63 }) }
			out << rune(cp)
			i = j + 1
		} else {
			out << runes[i]
			i++
		}
	}
	return xml.unescape_text(out.string()) or { out.string() }
}

fn main() {
	doc := xml.XMLDocument.from_string(xml_text) or {
		println(err)
		return
	}
	for student in doc.get_elements_by_tag('Student') {
		if name := student.attributes['Name'] {
			println(decode_refs(name))
		}
	}
}
