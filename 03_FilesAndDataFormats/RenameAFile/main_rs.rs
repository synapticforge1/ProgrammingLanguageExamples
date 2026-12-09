---
[dependencies]
---
use std::fs;
use std::env;

fn main() {
    // Removed 'mut' because cwd is not reassigned
    let cwd = env::current_dir().expect("Could not determine current directory");

    let targets = vec![
        ("docs/input.txt", "docs/output.txt"),
        ("docs", "mydocs"),
    ];

    for (old_name, new_name) in targets {
        let old_path = cwd.join(old_name);
        let new_path = cwd.join(new_name);

        // Check if the path exists before attempting rename
        if !old_path.exists() {
            println!("Skipping: '{}' not found in {:?}", old_name, cwd);
            continue;
        }

        match fs::rename(&old_path, &new_path) {
            Ok(_) => println!("Successfully renamed '{}' to '{}'", old_name, new_name),
            Err(e) => println!("Could not rename '{}': {}", old_name, e),
        }
    }
}