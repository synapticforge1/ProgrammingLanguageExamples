---
[dependencies]
csv = "1.3"
quick-xml = { version = "0.31", features = ["serialize"] }
serde = { version = "1.0", features = ["derive"] }
---
use csv::ReaderBuilder;
use quick_xml::events::{BytesEnd, BytesStart, BytesText, Event};
use quick_xml::Writer;
use std::collections::HashMap;
use std::io::Cursor;

/// Helper function to handle start tags and their attributes
fn write_start_tag(
    writer: &mut Writer<Cursor<Vec<u8>>>,
    tag: &str,
    key: &str,
    attr_map: &HashMap<String, HashMap<String, String>>,
) {
    let mut elem = BytesStart::new(tag);
    if let Some(a) = attr_map.get(key) {
        for (k, v) in a {
            elem.push_attribute((k.as_str(), v.as_str()));
        }
    }
    writer.write_event(Event::Start(elem)).unwrap();
}

fn csv2html_robust(
    txt: &str,
    header: bool,
    attr: HashMap<String, HashMap<String, String>>,
) -> String {
    let mut reader = ReaderBuilder::new()
        .has_headers(true)
        .trim(csv::Trim::All)
        .from_reader(txt.as_bytes());

    let mut writer = Writer::new_with_indent(Cursor::new(Vec::new()), b' ', 4);

    // <table>
    write_start_tag(&mut writer, "TABLE", "TABLE", &attr);

    // <thead>
    write_start_tag(&mut writer, "THEAD", "THEAD", &attr);
    writer.write_event(Event::Start(BytesStart::new("TR"))).unwrap();

    // Handle Headers
    let headers = reader.headers().unwrap().clone();
    if header {
        for name in &headers {
            writer.write_event(Event::Start(BytesStart::new("TD"))).unwrap();
            writer.write_event(Event::Text(BytesText::new(name))).unwrap();
            writer.write_event(Event::End(BytesEnd::new("TD"))).unwrap();
        }
    }
    writer.write_event(Event::End(BytesEnd::new("TR"))).unwrap();
    writer.write_event(Event::End(BytesEnd::new("THEAD"))).unwrap();

    // <tbody>
    write_start_tag(&mut writer, "TBODY", "TBODY", &attr);

    // Table Body Rows
    for result in reader.records() {
        let record = result.unwrap();
        write_start_tag(&mut writer, "TR", "TR", &attr);

        for field in record.iter() {
            write_start_tag(&mut writer, "TD", "TD", &attr);
            writer.write_event(Event::Text(BytesText::new(field))).unwrap();
            writer.write_event(Event::End(BytesEnd::new("TD"))).unwrap();
        }
        writer.write_event(Event::End(BytesEnd::new("TR"))).unwrap();
    }

    writer.write_event(Event::End(BytesEnd::new("TBODY"))).unwrap();
    writer.write_event(Event::End(BytesEnd::new("TABLE"))).unwrap();

    let result = writer.into_inner().into_inner();
    String::from_utf8(result).expect("Rendered HTML should be valid UTF-8")
}

fn main() {
    let csvtxt = "Character,Speech
The multitude,The messiah! Show us the messiah!
Brians mother,<angry>Now you listen here! He's not the messiah; he's a very naughty boy! Now go away!</angry>
The multitude,Who are you?
Brians mother,I'm his mother; that's who!
The multitude,Behold his mother! Behold his mother!";

    let mut attr_map: HashMap<String, HashMap<String, String>> = HashMap::new();

    let mut table_meta = HashMap::new();
    table_meta.insert("border".to_string(), "1".to_string());
    table_meta.insert("summary".to_string(), "csv2html extra program output".to_string());
    attr_map.insert("TABLE".to_string(), table_meta);

    let mut thead_meta = HashMap::new();
    thead_meta.insert("bgcolor".to_string(), "yellow".to_string());
    attr_map.insert("THEAD".to_string(), thead_meta);

    let mut tbody_meta = HashMap::new();
    tbody_meta.insert("bgcolor".to_string(), "orange".to_string());
    attr_map.insert("TBODY".to_string(), tbody_meta);

    let htmltxt = csv2html_robust(csvtxt, true, attr_map);

    println!("{}", htmltxt);
}