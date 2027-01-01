#! rsxtk csrun
---
[dependencies]
reqwest = { version = "0.11", features = ["blocking", "rustls-tls"], default-features = false }
base64 = "0.21"
---
// Rosetta Code: Base64 encode data - https://rosettacode.org/wiki/Base64_encode_data
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D34): with RC_OFFLINE=1, --offline, or when the fetch fails (note on stderr), it reads the saved rsc/favicon.ico instead.
// Changed (D99): the server's certificate is checked (the check was switched off).

use std::error::Error;
use base64::{Engine as _, engine::general_purpose};
use reqwest::header::USER_AGENT;

fn fetch() -> Result<Vec<u8>, Box<dyn Error>> {
    let url = "https://rosettacode.org/favicon.ico";

    // Build a client that uses rustls
    let client = reqwest::blocking::Client::builder()
        .use_rustls_tls()
        .build()?;

    let response = client.get(url)
        .header(USER_AGENT, "Mozilla/5.0 (Windows NT 10.0; Win64; x64)")
        .send()?;

    if !response.status().is_success() {
        return Err(format!("HTTP error! status: {}", response.status()).into());
    }

    Ok(response.bytes()?.to_vec())
}

fn main() -> Result<(), Box<dyn Error>> {
    let offline = std::env::var_os("RC_OFFLINE").is_some()
        || std::env::args().any(|a| a == "--offline");
    let bytes = if offline {
        std::fs::read("rsc/favicon.ico")?
    } else {
        match fetch() {
            Ok(b) => b,
            Err(e) => {
                eprintln!("Fetch failed ({}); reading rsc/favicon.ico instead", e);
                std::fs::read("rsc/favicon.ico")?
            }
        }
    };
    let out_base64 = general_purpose::STANDARD.encode(bytes);

    println!("{}", out_base64);

    Ok(())
}
