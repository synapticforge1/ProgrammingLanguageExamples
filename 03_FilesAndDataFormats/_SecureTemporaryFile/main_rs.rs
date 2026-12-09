#! rsxtk csrun
---
[dependencies]
tempfile = "3.24.0"
---
use tempfile::NamedTempFile;
use std::io::{self};

fn main() -> io::Result<()> {
    // 1. Unnamed File
    // Prefix with '_' to silence the 'unused variable' warning
    let _invisible = tempfile::tempfile()?;
    println!("<fdopen> - Handle opened successfully");

    // 2. Named File
    let visible = NamedTempFile::new()?;
    let path = visible.path().to_owned();
    
    // Path::exists() is available on the path object
    println!("{:?} - Exists: {}", path, path.exists());

    // Explicitly drop to trigger cleanup
    drop(visible);
    
    println!("Cleanup Check - Visible exists: {}", path.exists());
    Ok(())
}
