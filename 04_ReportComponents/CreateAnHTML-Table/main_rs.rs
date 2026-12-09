---
[dependencies]
rand = "0.8"
---
use rand::Rng;
use std::collections::HashMap; // Requires the 'rand' crate in Cargo.toml

fn rand_9999() -> u32 {
    let mut rng = rand::thread_rng();
    // In Rust, gen_range(1000..10000) is inclusive of 1000 and exclusive of 10000
    rng.gen_range(1000..10000)
}

fn tag(attr: &str, kwargs: HashMap<&str, String>) -> String {
    for (tag, txt) in kwargs {
        return format!("<{}{}>{}</{}>", tag, attr, txt, tag);
    }
    String::new()
}

fn main() {
    // 1. Generate Header
    let header_cells: String = vec!["", "X", "Y", "Z"]
        .into_iter()
        .map(|txt| {
            let mut h = HashMap::new();
            h.insert("th", txt.to_string());
            tag("", h)
        })
        .collect();

    let mut header_map = HashMap::new();
    header_map.insert("tr", header_cells);
    let header = tag("", header_map) + "\n";

    // 2. Generate Rows
    let rows: String = (0..5)
        .map(|i| {
            let mut td_bold_map = HashMap::new();
            td_bold_map.insert("td", (i + 1).to_string());
            let first_cell = tag(" style=\"font-weight: bold;\"", td_bold_map);

            let other_cells: String = (0..3)
                .map(|_| {
                    let mut h = HashMap::new();
                    h.insert("td", rand_9999().to_string());
                    tag("", h)
                })
                .collect();

            let mut tr_map = HashMap::new();
            tr_map.insert("tr", format!("{}{}", first_cell, other_cells));
            tag("", tr_map)
        })
        .collect::<Vec<String>>()
        .join("\n");

    // 3. Wrap in Table
    let mut table_map = HashMap::new();
    table_map.insert("table", format!("\n{}{}\n", header, rows));
    let table = tag("", table_map);

    println!("{}", table);
}
