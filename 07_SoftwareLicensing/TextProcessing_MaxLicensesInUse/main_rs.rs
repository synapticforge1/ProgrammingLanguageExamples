---
[dependencies]
---
// Rosetta Code: Text processing/Max licenses in use - https://rosettacode.org/wiki/Text_processing/Max_licenses_in_use
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.

use std::env;
use std::fs::File;
use std::io::{self, BufRead};

fn main() -> io::Result<()> {
    let mut out_count: i32 = 0;
    let mut max_out: i32 = -1;
    let mut max_times: Vec<String> = Vec::new();

    let cwd = env::current_dir()?;
    let file_path = cwd.join("rsc/mlijobs.txt");

    let file = File::open(file_path)?;
    let lines = io::BufReader::new(file).lines();

    for line in lines {
        let job = line?;
        out_count += if job.contains("OUT") { 1 } else { -1 };
        if out_count > max_out {
            max_out = out_count;
            max_times.clear();
        }
        if out_count == max_out {
            let parts: Vec<&str> = job.split_whitespace().collect();
            if parts.len() > 3 {
                max_times.push(parts[3].to_string());
            }
        }
    }

    println!("Maximum simultaneous license use is {} at the following times:", max_out);
    for time in max_times {
        println!("  {}", time);
    }

    Ok(())
}
