#! rsxtk csrun
---
[dependencies]
tempfile = "3.24.0"
---
// Rosetta Code: Secure temporary file - https://rosettacode.org/wiki/Secure_temporary_file
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: prints no temporary path (it differs between machines), so the output is three fixed lines; the named file is also written and read back.
use std::io::{self, Read, Seek, Write};
use tempfile::NamedTempFile;

fn main() -> io::Result<()> {
    // 1. Unnamed File
    // Prefix with '_' to silence the 'unused variable' warning
    let _invisible = tempfile::tempfile()?;

    // 2. Named File
    let mut visible = NamedTempFile::new()?;
    let path = visible.path().to_owned();

    // Path::exists() is available on the path object
    println!("Temporary file created exclusively - Exists: {}", path.exists());

    visible.write_all(b"Hello, temporary file")?;
    visible.flush()?;
    visible.rewind()?;
    let mut text = String::new();
    visible.read_to_string(&mut text)?;
    println!("Wrote and read back: {}", text);

    // Explicitly drop to trigger cleanup
    drop(visible);

    println!("Cleanup Check - Exists: {}", path.exists());
    Ok(())
}
