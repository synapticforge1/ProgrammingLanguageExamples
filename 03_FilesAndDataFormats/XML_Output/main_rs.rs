---
[dependencies]
quick-xml = "0.23.0"
---

use quick_xml::events::{BytesDecl, BytesEnd, BytesStart, BytesText, Event};
use quick_xml::Writer;
use std::io::Cursor;

fn main() {
    let names = vec!["April", "Tam O'Shanter", "Emily"];
    let remarks = vec![
        "Bubbly: I'm > Tam and <= Emily",
        "Burns: \"When chapman billies leave the street ...\"",
        "Short & shrift",
    ];

    let mut buffer = Vec::new();
    // 4 spaces per indent level
    let mut writer = Writer::new_with_indent(Cursor::new(&mut buffer), b' ', 4);

    // XML declaration
    writer
        .write_event(Event::Decl(BytesDecl::new(b"1.0", Some(b"UTF-8"), Some(b"yes"))))
        .unwrap();

    // Newline after declaration
    writer
        .write_event(Event::Text(BytesText::from_plain(b"\n")))
        .unwrap();

    // Start root element — writer will add newline + indent automatically after this
    writer
        .write_event(Event::Start(BytesStart::borrowed_name(b"CharacterRemarks").to_owned()))
        .unwrap();

    // Now write each Character — each will be properly indented
    for i in 0..names.len() {
        let mut elem = BytesStart::borrowed_name(b"Character");
        elem.push_attribute(("name", names[i].as_ref()));

        writer.write_event(Event::Start(elem.to_owned())).unwrap();
        writer.write_event(Event::Text(BytesText::from_escaped(remarks[i].as_bytes()))).unwrap();
        writer.write_event(Event::End(elem.to_end())).unwrap();
    }

    // Close root — writer adds proper dedent + newline
    writer
        .write_event(Event::End(BytesEnd::borrowed(b"CharacterRemarks")))
        .unwrap();

    // Optional final newline
    writer
        .write_event(Event::Text(BytesText::from_plain(b"\n")))
        .unwrap();

    let xml_string = String::from_utf8(buffer).unwrap();
    println!("{}", xml_string);
}