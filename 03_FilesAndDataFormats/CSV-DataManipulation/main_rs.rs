---
[dependencies]
---
// Rosetta Code: CSV data manipulation - https://rosettacode.org/wiki/CSV_data_manipulation
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_rs/ folder on a copy of rsc/data.csv (removed at the end), prints the revised file, and retries removal (Windows can briefly hold a deleted file).
// Changed: the paths no longer start with "/" (cwd.join("/rsc/...") replaced the whole path and found no file).
use std::env;
use std::error::Error;
use std::fs::{self, File};
use std::io::{BufRead, BufReader, Write};
use std::path::{Path, PathBuf};

// Windows can briefly hold a deleted file, so removal retries.
fn remove_work(work: &Path) {
    for _ in 0..50 {
        let _ = fs::remove_dir_all(work);
        if !work.exists() {
            return;
        }
        std::thread::sleep(std::time::Duration::from_millis(20));
    }
    panic!("cannot remove work_rs");
}

fn main() -> Result<(), Box<dyn Error>> {
    // Use current_dir() instead of current_exe() for better platform support
    let cwd = env::current_dir()?;
    let work = cwd.join("work_rs");
    remove_work(&work);
    fs::create_dir_all(&work)?;
    fs::copy(cwd.join("rsc/data.csv"), work.join("data.csv"))?;

    let input_path = work.join("data.csv");
    let output_path = work.join("data_revised_rs.csv");

    let mut rows = read_sample(&input_path)?;
    append_sum(&mut rows);
    write_changes(&output_path, rows)?;

    print!("{}", fs::read_to_string(&output_path)?);
    remove_work(&work);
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
