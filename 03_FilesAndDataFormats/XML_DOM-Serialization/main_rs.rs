---
[dependencies]
quick-xml = { version = "0.31", features = ["serialize"] }
serde = { version = "1.0", features = ["derive"] }
---

use quick_xml::events::{BytesEnd, BytesStart, BytesText, Event};
use quick_xml::Writer;
use std::io::Cursor;

fn main() {
    let mut writer = Writer::new_with_indent(Cursor::new(Vec::new()), b' ', 4);

    // XML declaration
    writer
        .write_event(Event::PI(BytesText::new("xml version=\"1.0\" encoding=\"UTF-8\"")))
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