#!rsxtk csrun
---
[dependencies]
reqwest = { version = "0.11", features = ["json"] }
tokio = { version = "1.51.6", features = ["sync", "macros", "rt"] }
regex = "1"
---
// Rosetta Code: Web scraping - https://rosettacode.org/wiki/Web_scraping
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D99): tokio 1.51.6 or later (older versions have a known security problem).
use regex::Regex;
use std::error::Error;

const URL: &str = "https://www.timeanddate.com/worldclock/timezone/utc";
const SAVED: &str = "rsc/utc_page.html";

async fn fetch_live() -> Result<String, Box<dyn Error>> {
    let client = reqwest::Client::builder()
        .user_agent("Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120 Safari/537.36")
        .timeout(std::time::Duration::from_secs(15))
        .build()?;
    // reqwest's default get is async
    Ok(client.get(URL).send().await?.error_for_status()?.text().await?)
}

#[tokio::main(flavor = "current_thread")] // WASM is single-threaded
async fn main() -> Result<(), Box<dyn Error>> {
    let offline = std::env::var("RC_OFFLINE").map_or(false, |v| v == "1")
        || std::env::args().skip(1).any(|a| a == "--offline");
    let mut body = None;
    if !offline {
        match fetch_live().await {
            Ok(b) => body = Some(b),
            Err(e) => eprintln!("live fetch failed, using saved page {}: {}", SAVED, e),
        }
    }
    let body = match body {
        Some(b) => b,
        None => std::fs::read_to_string(SAVED)?,
    };

    let t = Regex::new(r"id=ct\s[^>]*>([^<]*)<")?.captures(&body);
    let d = Regex::new(r"id=ctdat>([^<]*)<")?.captures(&body);
    match (t, d) {
        (Some(t), Some(d)) => println!("{} {} UTC", &d[1], &t[1]),
        _ => eprintln!("time not found in page"),
    }
    Ok(())
}
