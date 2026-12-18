---
[dependencies]
---
// Rosetta Code: Create a file - https://rosettacode.org/wiki/Create_a_file
// Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_rs/ folder (removed at the end), creates output.txt and docs/ as the task names them, prints relative names, skips the filesystem root (it needs administrator rights), and retries removal (Windows can briefly hold a deleted file).
use std::env;
use std::fs::{self, OpenOptions};

// Windows can briefly hold a deleted file, so removal retries.
fn remove_work(work: &std::path::Path) {
    for _ in 0..50 {
        let _ = fs::remove_dir_all(work);
        if !work.exists() {
            return;
        }
        std::thread::sleep(std::time::Duration::from_millis(20));
    }
    panic!("cannot remove work_rs");
}

fn main() {
    // Get current working directory
    let cwd = env::current_dir().expect("Failed to get CWD");
    let work = cwd.join("work_rs");
    remove_work(&work);
    fs::create_dir_all(&work).expect("Failed to create work_rs");

    let file_paths = vec!["output.txt"];

    let dir_paths = vec!["docs"];

    // Handle Directories
    for name in dir_paths {
        let path = work.join(name);
        match fs::create_dir(&path) {
            Ok(_) => println!("{} successfully created", name),
            Err(e) if e.kind() == std::io::ErrorKind::AlreadyExists => {
                println!("{} already exists", name)
            }
            Err(e) => eprintln!("Error creating directory {}: {}", name, e),
        }
    }

    // Handle Files
    for name in file_paths {
        let path = work.join(name);
        let result = OpenOptions::new()
            .write(true)
            .create_new(true) // This is the equivalent of 'x' in Python
            .open(&path);

        match result {
            Ok(_) => println!("{} successfully created", name),
            Err(e) if e.kind() == std::io::ErrorKind::AlreadyExists => {
                println!("{} already exists", name)
            }
            Err(e) => eprintln!("Error creating {}: {}", name, e),
        }
    }

    println!("Filesystem root skipped (D82): creating files there needs administrator rights");
    remove_work(&work);
}
