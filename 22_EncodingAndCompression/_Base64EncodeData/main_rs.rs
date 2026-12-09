#! rsxtk csrun
---
[dependencies]
reqwest = { version = "0.11", features = ["blocking", "rustls-tls"], default-features = false }
base64 = "0.21"
---

use std::error::Error;
use base64::{Engine as _, engine::general_purpose};
use reqwest::header::USER_AGENT;

fn main() -> Result<(), Box<dyn Error>> {
    let url = "https://rosettacode.org/favicon.ico";

    // Build a client that uses rustls and ignores certificate errors if necessary
    let client = reqwest::blocking::Client::builder()
        .use_rustls_tls()
        .danger_accept_invalid_certs(true) // Use this if the handshake still fails
        .build()?;

    let response = client.get(url)
        .header(USER_AGENT, "Mozilla/5.0 (Windows NT 10.0; Win64; x64)")
        .send()?;

    if !response.status().is_success() {
        eprintln!("HTTP error! status: {}", response.status());
        return Ok(());
    }

    let bytes = response.bytes()?;
    let out_base64 = general_purpose::STANDARD.encode(bytes);

    println!("{}", out_base64);

    Ok(())
}