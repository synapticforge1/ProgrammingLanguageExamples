---
[dependencies]
---
// Rosetta Code: Text processing/1 - https://rosettacode.org/wiki/Text_processing/1
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
use std::fs::File;
use std::io::{BufRead, BufReader};
use std::path::Path;

fn main() {
    let path = Path::new("rsc/readings.txt");
    let file = match File::open(path) {
        Ok(f) => f,
        Err(_) => {
            eprintln!("Error: readings.txt not found.");
            return;
        }
    };

    let reader = BufReader::new(file);
    let mut grand_total = 0.0;
    let mut readings_count = 0;
    let mut max_run: i32 = -1;
    let mut run = 0;
    let mut finish_line = String::new();
    let mut last_date = String::new();

    for line_result in reader.lines() {
        let line = match line_result {
            Ok(l) => l,
            Err(_) => continue,
        };
        
        let fields: Vec<&str> = line.split_whitespace().collect();
        if fields.is_empty() { continue; }
        
        let date = fields[0].to_string();
        last_date = date.clone();

        if fields.len() == 49 {
            let mut accept = 0;
            let mut total = 0.0;

            for i in (1..fields.len()).step_by(2) {
                let val: f64 = fields[i].parse().unwrap_or(0.0);
                let flag: i32 = fields[i + 1].parse().unwrap_or(0);

                if flag >= 1 {
                    accept += 1;
                    total += val;
                    if run > max_run {
                        max_run = run;
                        finish_line = date.clone();
                    }
                    run = 0;
                } else {
                    run += 1;
                }
            }

            grand_total += total;
            readings_count += accept;

            if accept > 0 {
                println!(
                    "Line:  {}  Reject: {:2}  Accept: {:2}  Line_tot: {:7.3}  Line_avg: {:7.3}",
                    date, (24 - accept), accept, total, total / accept as f64
                );
            } else {
                println!("Line:  {}  Reject: 24  Accept:  0  Line_tot:   0.000  Line_avg:   0.000", date);
            }
        } else {
            println!("Line:  {} does not have 49 fields and has been ignored", date);
        }
    }

    if run > max_run {
        max_run = run;
        finish_line = last_date;
    }

    let average = if readings_count > 0 { grand_total / readings_count as f64 } else { 0.0 };

    println!("\nFile     = readings.txt");
    println!("Total    = {:7.3}", grand_total);
    println!("Readings = {}", readings_count);
    println!("Average  = {:<7.3}", average);
    println!("\nMaximum run of {} consecutive false readings", max_run);
    println!("ends at line starting with date: {}", finish_line);
}