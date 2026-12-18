---
[dependencies]
---
// Rosetta Code: Rename a file - https://rosettacode.org/wiki/Rename_a_file
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_rs/ copy of docs/ (removed at the end) so the folder stays unchanged, prints relative names, and skips the filesystem root (needs administrator rights). Windows can briefly lock a just-written directory, so a failed rename is retried. Removal of the work folder is retried too (Windows can briefly hold a deleted file).
use std::env;
use std::fs;
use std::thread::sleep;
use std::time::Duration;

// Remove the work folder, retrying while it is still there (Windows can briefly hold a deleted file).
fn remove_work(work: &std::path::Path) {
    for _ in 0..50 {
        let _ = fs::remove_dir_all(work);
        if !work.exists() {
            return;
        }
        sleep(Duration::from_millis(20));
    }
    panic!("Could not remove work_rs");
}

fn main() {
    // Removed 'mut' because cwd is not reassigned
    let cwd = env::current_dir().expect("Could not determine current directory");
    let work = cwd.join("work_rs");
    remove_work(&work);
    fs::create_dir_all(work.join("docs")).expect("Could not create work_rs/docs");
    fs::copy(cwd.join("docs/input.txt"), work.join("docs/input.txt")).expect("Could not copy docs/input.txt");

    let targets = vec![
        ("docs/input.txt", "docs/output.txt"),
        ("docs", "mydocs"),
    ];

    for (old_name, new_name) in targets {
        let old_path = work.join(old_name);
        let new_path = work.join(new_name);

        // Check if the path exists before attempting rename
        if !old_path.exists() {
            println!("Skipping: '{}' not found", old_name);
            continue;
        }

        let mut result = fs::rename(&old_path, &new_path);
        for _ in 0..100 {
            if result.is_ok() {
                break;
            }
            sleep(Duration::from_millis(20));
            result = fs::rename(&old_path, &new_path);
        }
        match result {
            Ok(_) => println!("Renamed {} to {}", old_name, new_name),
            Err(e) => println!("Could not rename '{}': {}", old_name, e),
        }
    }

    println!("mydocs/output.txt exists: {}", work.join("mydocs/output.txt").exists());
    remove_work(&work);
    println!("Filesystem root: skipped (needs administrator rights)");
}
