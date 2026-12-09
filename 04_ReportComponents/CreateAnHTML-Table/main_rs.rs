// Rosetta Code: Create an HTML table - https://rosettacode.org/wiki/Create_an_HTML_table
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
use std::collections::HashMap;
use std::sync::atomic::{AtomicUsize, Ordering};

// The random numbers are replaced by one fixed table so the output is deterministic.
const FIXED: [u32; 15] = [4821, 7305, 1962, 9140, 2577, 6038, 3316, 8891, 5724,
                          7059, 1483, 9276, 2648, 6512, 3897];
static NEXT: AtomicUsize = AtomicUsize::new(0);

fn rand_9999() -> u32 {
    FIXED[NEXT.fetch_add(1, Ordering::SeqCst)]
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
