---
[dependencies]
---

use std::collections::HashMap;
use std::fs::File;
use std::io::{self, BufRead, BufReader};

fn main() -> io::Result<()> {
    // Determine path relative to the current working directory
    let mut file_path = std::env::current_dir()?;
    file_path.push("/rsc/readings.txt");

    let file = File::open(&file_path)?;
    let reader = BufReader::new(file);

    let mut count = 0;
    let mut invalid = 0;
    let mut all_good = 0;
    let mut date_map: HashMap<String, i32> = HashMap::new();

    for line_result in reader.lines() {
        let line = line_result?;
        let trimmed = line.trim();
        if trimmed.is_empty() {
            continue;
        }

        count += 1;
        // split_whitespace() handles any number of whitespace characters
        let fields: Vec<&str> = trimmed.split_whitespace().collect();

        if fields.len() == 49 {
            let date = fields[0].to_string();
            *date_map.entry(date).or_insert(0) += 1;

            let mut good_count = 0;
            // Iterate from index 2 to 48, stepping by 2
            for i in (2..49).step_by(2) {
                if let Ok(val) = fields[i].parse::<i32>() {
                    if val >= 1 {
                        good_count += 1;
                    }
                }
            }

            if good_count == 24 {
                all_good += 1;
            }
        } else {
            invalid += 1;
        }
    }

    println!("File = {}", file_path.display());
    println!("\nDuplicated dates:");
    for (date, v) in &date_map {
        if *v > 1 {
            println!("  {} ({} times)", date, v);
        }
    }

    let count_f = count as f64;
    println!("\nTotal number of records   : {}", count);
    if count > 0 {
        println!(
            "Number of invalid records : {} ({:.2}%)",
            invalid,
            (invalid as f64 / count_f) * 100.0
        );
        println!(
            "Number which are all good : {} ({:.2}%)",
            all_good,
            (all_good as f64 / count_f) * 100.0
        );
    }

    Ok(())
}
