// Rosetta Code: Write entire file - https://rosettacode.org/wiki/Write_entire_file
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_rs/ folder and removes it at the end, so the example folder stays unchanged. Retries removal (Windows can briefly hold a deleted file).
use std::fs::{self, File};
use std::io::Write;
use std::path::Path;
use std::thread::sleep;
use std::time::Duration;

// Remove the work folder, retrying while it still exists (Windows can briefly hold a deleted file).
fn remove_work() -> std::io::Result<()> {
    for _ in 0..50 {
        let _ = fs::remove_dir_all("work_rs");
        if !Path::new("work_rs").exists() {
            return Ok(());
        }
        sleep(Duration::from_millis(20));
    }
    Err(std::io::Error::other("cannot remove work_rs"))
}

fn main() -> std::io::Result<()> {
    remove_work()?;
    fs::create_dir_all("work_rs")?;

    let data = "Old content, longer than the new text.";
    let mut file = File::create("work_rs/filename.txt")?;
    write!(file, "{}", data)?;
    drop(file);
    println!("wrote filename.txt ({} bytes)", fs::metadata("work_rs/filename.txt")?.len());

    let data = "Sample text.";
    let mut file = File::create("work_rs/filename.txt")?;
    write!(file, "{}", data)?;
    drop(file);
    println!("overwrote filename.txt ({} bytes)", fs::metadata("work_rs/filename.txt")?.len());

    println!("read back: {}", fs::read_to_string("work_rs/filename.txt")?);
    remove_work()?;
    Ok(())
}
