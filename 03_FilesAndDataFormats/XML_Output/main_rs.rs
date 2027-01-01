---
[dependencies]
quick-xml = "0.43"
---
// Rosetta Code: XML/Output - https://rosettacode.org/wiki/XML/Output
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: no XML declaration (the task makes it optional, expected_output.txt has none), and the remarks and names are escaped here (& < > and, in attributes, ") because from_escaped writes its text as given.
// Changed (D99): quick-xml 0.43 (older versions have known security problems).
use quick_xml::events::attributes::Attribute;
use quick_xml::events::{BytesEnd, BytesStart, BytesText, Event};
use quick_xml::name::QName;
use quick_xml::Writer;
use std::borrow::Cow;
use std::io::Cursor;

fn esc(s: &str, quote: bool) -> String {
    let t = s.replace('&', "&amp;").replace('<', "&lt;").replace('>', "&gt;");
    if quote { t.replace('"', "&quot;") } else { t }
}

fn main() {
    let names = vec!["April", "Tam O'Shanter", "Emily"];
    let remarks = vec![
        "Bubbly: I'm > Tam and <= Emily",
        "Burns: \"When chapman billies leave the street ...\"",
        "Short & shrift",
    ];

    let mut buffer = Vec::new();
    // 4 spaces per indent level
    let mut writer = Writer::new_with_indent(Cursor::new(&mut buffer), ' ', 4);

    // Start root element — writer will add newline + indent automatically after this
    writer
        .write_event(Event::Start(BytesStart::new("CharacterRemarks")))
        .unwrap();

    // Now write each Character — each will be properly indented
    for i in 0..names.len() {
        let mut elem = BytesStart::new("Character");
        let name = esc(names[i], true);
        elem.push_attribute(Attribute { key: QName("name"), value: Cow::Borrowed(name.as_str()) });

        writer.write_event(Event::Start(elem.to_owned())).unwrap();
        writer.write_event(Event::Text(BytesText::from_escaped(esc(remarks[i], false)))).unwrap();
        writer.write_event(Event::End(elem.to_end())).unwrap();
    }

    // Close root — writer adds proper dedent + newline
    writer
        .write_event(Event::End(BytesEnd::new("CharacterRemarks")))
        .unwrap();

    // Optional final newline
    writer
        .write_event(Event::Text(BytesText::new("\n")))
        .unwrap();

    let xml_string = String::from_utf8(buffer).unwrap();
    println!("{}", xml_string);
}