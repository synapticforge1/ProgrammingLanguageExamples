---
[dependencies]
roxmltree = "0.20"
---
use roxmltree::Document;
use std::fs;

fn main() -> Result<(), Box<dyn std::error::Error>> {
    // Read the external XML file
    let xml_data = fs::read_to_string("/rsc/test3.xml")?;

    // Parse the XML
    let doc = Document::parse(&xml_data)?;
    let root = doc.root_element();

    // 1. Find the first item
    // In roxmltree, we use descendants() to mimic Python's .find(".//item")
    if let Some(first_item) = root.descendants().find(|n| n.has_tag_name("item")) {
        let upc = first_item.attribute("upc").unwrap_or("");
        let stock = first_item.attribute("stock").unwrap_or("");
        println!("For the first item :  upc = {} and stock = {}", upc, stock);
    }

    // 2. Find all prices
    let prices: Vec<_> = root
        .descendants()
        .filter(|n| n.has_tag_name("price"))
        .filter_map(|n| n.text())
        .collect();

    print!("\nThe prices of each item are : ");
    for price in &prices {
        print!("{}  ", price);
    }
    println!();

    // 3. Find all names
    println!("\nThe names of each item are as follows :");
    root.descendants()
        .filter(|n| n.has_tag_name("name"))
        .for_each(|n| {
            if let Some(name_text) = n.text() {
                println!("  {}", name_text);
            }
        });

    Ok(())
}
