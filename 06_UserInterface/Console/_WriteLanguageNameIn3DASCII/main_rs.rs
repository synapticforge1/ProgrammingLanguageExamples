#! rsxtk csrun
---
[dependencies]
ureq = { version = "2.9", features = ["tls"] } # Pure Rust HTTP
html-escape = "0.2"                            # Pure Rust HTML decoding
---

use ureq;
use html_escape::decode_html_entities;

fn main() {
    let text = "Rust";
    let font = "larry3d";
    let url = format!(
        "http://www.network-science.de/ascii/ascii.php?TEXT={}&FONT={}&RICH=no&FORM=left&WIDT=1000",
        text, font
    );

    // Fetch the content using ureq (Pure Rust)
    match ureq::get(&url).call() {
        Ok(response) => {
            // Read response body to string
            let html_content = response.into_string().unwrap_or_default();

            // Define markers for parsing
            let pre_ascii = "<TD><PRE>";
            let post_ascii = "\n</PRE>";

            if let Some(start_index) = html_content.find(pre_ascii) {
                let start_pos = start_index + pre_ascii.len();
                
                // Find the end tag relative to the start
                if let Some(end_index) = html_content[start_pos..].find(post_ascii) {
                    let raw_ascii = &html_content[start_pos..start_pos + end_index];

                    // Decode HTML entities (e.g., &gt; to >) using pure Rust crate
                    let decoded_ascii = decode_html_entities(raw_ascii);

                    println!("{}", decoded_ascii);
                } else {
                    println!("Could not find the closing ASCII container.");
                }
            } else {
                println!("Could not find the ASCII container in the response.");
            }
        }
        Err(e) => println!("Error fetching ASCII art: {}", e),
    }
}