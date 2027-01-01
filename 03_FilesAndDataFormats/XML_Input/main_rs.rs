---
[dependencies]
quick-xml = "0.43"
---
// Rosetta Code: XML/Input - https://rosettacode.org/wiki/XML/Input
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D99): quick-xml 0.43 (older versions have known security problems).

use quick_xml::events::Event;
use quick_xml::{Reader, Error as XmlError, XmlVersion};

fn main() -> Result<(), XmlError> {
    let xml = r#"
<Students>
    <Student Name="April" Gender="F" DateOfBirth="1989-01-02" />
    <Student Name="Bob" Gender="M"  DateOfBirth="1990-03-04" />
    <Student Name="Chad" Gender="M"  DateOfBirth="1991-05-06" />
    <Student Name="Dave" Gender="M"  DateOfBirth="1992-07-08">
        <Pet Type="dog" Name="Rover" />
    </Student>
    <Student DateOfBirth="1993-09-10" Gender="F" Name="&#x00C9;mily" />
</Students>
"#;

    let mut reader = Reader::from_str(xml.trim());
    reader.config_mut().trim_text(true);

    loop {
        match reader.read_event()? {
            Event::Start(ref e) | Event::Empty(ref e) if e.name().as_ref() == "Student" => {
                for attr_res in e.attributes() {
                    let attr = attr_res?;
                    if attr.key.as_ref() == "Name" {
                        let name = attr.normalized_value(XmlVersion::Implicit1_0)?;
                        println!("{}", name);
                    }
                }
            }
            Event::Eof => break,
            _ => (),
        }
    }

    Ok(())
}