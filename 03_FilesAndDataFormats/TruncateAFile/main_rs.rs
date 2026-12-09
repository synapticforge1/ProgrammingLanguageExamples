---
[dependencies]
---
use std::fs::{self, OpenOptions};
use std::path::PathBuf;
use std::io::{self, Seek, SeekFrom};

fn truncate_file(file_path: &PathBuf, new_size: u64) -> io::Result<()> {
    // 1. Get metadata to check if file exists and get its size
    let metadata = fs::metadata(file_path)?;
    
    if new_size >= metadata.len() {
        println!("Requested size ({} bytes) is not smaller than current size ({} bytes).", 
                 new_size, metadata.len());
        return Ok(());
    }

    // 2. Open with write access
    let mut file = OpenOptions::new()
        .write(true)
        .open(file_path)?;

    // 3. Perform the truncation
    file.set_len(new_size)?;

    // 4. Sync and reset cursor (good practice for file integrity)
    file.seek(SeekFrom::Start(0))?;
    
    println!("Successfully truncated {:?} to {} bytes.", file_path.file_name().unwrap(), new_size);
    Ok(())
}

fn main() {
    // Use current_dir() to find the file in the folder where you run the command
    match std::env::current_dir() {
        Ok(mut path) => {
            path.push("/rsc/test.txt");
            
            if let Err(e) = truncate_file(&path, 10) {
                // This will now catch "File Not Found" specifically
                eprintln!("Error: {}. Path searched: {:?}", e, path);
            }
        }
        Err(e) => eprintln!("Could not determine current directory: {}", e),
    }
}