---
[dependencies]
quick-xml = { version = "0.31", features = ["serialize"] }
serde = { version = "1.0", features = ["derive"] }
---
// Rosetta Code: XML/DOM serialization - https://rosettacode.org/wiki/XML/DOM_serialization
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: writes the declaration as <?xml version="1.0" ?> as the task shows it (no encoding, no escaped quotes).

use quick_xml::events::{BytesEnd, BytesStart, BytesText, Event};
use quick_xml::Writer;
use std::io::Cursor;

fn main() {
    let mut writer = Writer::new_with_indent(Cursor::new(Vec::new()), b' ', 4);

    // XML declaration
    writer
        .write_event(Event::PI(BytesText::from_escaped("xml version=\"1.0\" ")))
        .unwrap();
    writer.write_event(Event::Text(BytesText::new("\n"))).unwrap();

    // <root>
    writer.write_event(Event::Start(BytesStart::new("root"))).unwrap();

    // <element>Some text here</element>
    writer.write_event(Event::Start(BytesStart::new("element"))).unwrap();
    writer
        .write_event(Event::Text(BytesText::new("Some text here")))
        .unwrap();
    writer.write_event(Event::End(BytesEnd::new("element"))).unwrap();

    // </root>
    writer.write_event(Event::End(BytesEnd::new("root"))).unwrap();

    let pretty_xml = String::from_utf8(writer.into_inner().into_inner()).unwrap();
    println!("{}", pretty_xml);
}