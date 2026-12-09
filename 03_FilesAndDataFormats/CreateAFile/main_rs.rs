---
[dependencies]
---
use std::env;
use std::fs::{self, OpenOptions};

fn main() {
    // Get current working directory
    let cwd = env::current_dir().expect("Failed to get CWD");

    let file_paths = vec![cwd.join("docs_rs/output_rs.txt")];

    let dir_paths = vec![cwd.join("docs_rs")];

    // Handle Directories
    for path in dir_paths {
        match fs::create_dir(&path) {
            Ok(_) => println!("{:?} successfully created", path),
            Err(e) if e.kind() == std::io::ErrorKind::AlreadyExists => {
                println!("{:?} already exists", path)
            }
            Err(e) => eprintln!("Error creating directory {:?}: {}", path, e),
        }
    }

    // Handle Files
    for path in file_paths {
        let result = OpenOptions::new()
            .write(true)
            .create_new(true) // This is the equivalent of 'x' in Python
            .open(&path);

        match result {
            Ok(_) => println!("{:?} successfully created", path),
            Err(e) if e.kind() == std::io::ErrorKind::AlreadyExists => {
                println!("{:?} already exists", path)
            }
            Err(e) => eprintln!("Error creating {:?}: {}", path, e),
        }
    }
}
