extern crate base64;
extern crate reqwest;

use base64::encode;
use reqwest::blocking::get;
use std::io::Read;

fn main() {
    if let Ok(mut response) = get("http://rosettacode.org/favicon.ico") {
        let mut buffer = Vec::new();
        if response.read_to_end(&mut buffer).is_ok() {
            println!("{}", encode(&buffer));
        }
    }
}