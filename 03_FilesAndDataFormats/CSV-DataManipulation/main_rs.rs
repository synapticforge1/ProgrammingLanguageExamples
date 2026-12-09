---
[dependencies]
---
use std::env;
use std::error::Error;
use std::fs::File;
use std::io::{BufRead, BufReader, Write};
use std::path::PathBuf;

fn main() -> Result<(), Box<dyn Error>> {
    // Use current_dir() instead of current_exe() for better platform support
    let cwd = env::current_dir()?;

    let input_path = cwd.join("/rsc/data.csv");
    let output_path = cwd.join("/rsc/data_revised_rs.csv");

    let mut rows = read_sample(&input_path)?;
    append_sum(&mut rows);
    write_changes(&output_path, rows)?;

    Ok(())
}

fn read_sample(path: &PathBuf) -> Result<Vec<Vec<String>>, Box<dyn Error>> {
    let file = File::open(path)?;
    let reader = BufReader::new(file);
    let mut rows = Vec::new();

    for line in reader.lines() {
        let line = line?;
        let row: Vec<String> = line.split(',').map(|s| s.trim().to_string()).collect();
        rows.push(row);
    }
    Ok(rows)
}

fn append_sum(rows: &mut Vec<Vec<String>>) {
    if rows.is_empty() {
        return;
    }

    // Handle Header
    rows[0].push("SUM".to_string());

    // Handle Data
    for i in 1..rows.len() {
        let row = &rows[i];
        let sum_val: String = row
            .iter()
            .map(|x| x.parse::<i32>())
            .collect::<Result<Vec<i32>, _>>()
            .map(|nums| nums.iter().sum::<i32>().to_string())
            .unwrap_or_else(|_| "NA".to_string());

        rows[i].push(sum_val);
    }
}

fn write_changes(path: &PathBuf, rows: Vec<Vec<String>>) -> Result<(), Box<dyn Error>> {
    let mut file = File::create(path)?;
    for row in rows {
        writeln!(file, "{}", row.join(","))?;
    }
    Ok(())
}
