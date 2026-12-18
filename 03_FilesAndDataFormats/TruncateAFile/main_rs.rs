---
[dependencies]
---
// Rosetta Code: Truncate a file - https://rosettacode.org/wiki/Truncate_a_file
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D82): works on a copy in work_rs/ (removed at the end) so rsc/test.txt stays unchanged; fixed the path
// (push of "/rsc/test.txt" replaced the whole path); prints before/after lines and fixed messages (no machine paths); removal retries (Windows can briefly hold a deleted file).
use std::fs::{self, OpenOptions};
use std::io::{self, Seek, SeekFrom};
use std::path::PathBuf;

fn truncate_file(file_path: &PathBuf, new_size: u64) -> io::Result<()> {
    // 1. Get metadata to check if file exists and get its size
    let metadata = match fs::metadata(file_path) {
        Ok(m) => m,
        Err(e) if e.kind() == io::ErrorKind::NotFound => {
            println!("File not found");
            return Ok(());
        }
        Err(e) => return Err(e),
    };

    if new_size >= metadata.len() {
        println!("Requested file size isn't less than existing size");
        return Ok(());
    }

    // 2. Open with write access
    let mut file = OpenOptions::new().write(true).open(file_path)?;

    // 3. Perform the truncation
    file.set_len(new_size)?;

    // 4. Sync and reset cursor (good practice for file integrity)
    file.seek(SeekFrom::Start(0))?;

    println!("Truncated {} to {} bytes", file_path.file_name().unwrap().to_string_lossy(), new_size);
    Ok(())
}

// retries removal (Windows can briefly hold a deleted file)
fn remove_work(work: &PathBuf) {
    for _ in 0..50 {
        let _ = fs::remove_dir_all(work);
        // metadata errors other than NotFound count as "still there"
        if let Err(e) = fs::metadata(work) {
            if e.kind() == std::io::ErrorKind::NotFound {
                return;
            }
        }
        std::thread::sleep(std::time::Duration::from_millis(20));
    }
    fs::remove_dir_all(work).unwrap();
}

fn main() {
    let work = PathBuf::from("work_rs");
    remove_work(&work);
    fs::create_dir_all(&work).unwrap();
    let path = work.join("test.txt");
    fs::copy("rsc/test.txt", &path).unwrap();
    println!("before: test.txt has {} bytes", fs::metadata(&path).unwrap().len());
    if let Err(e) = truncate_file(&path, 10) {
        eprintln!("Error: {}", e);
    }
    let text = String::from_utf8(fs::read(&path).unwrap()).unwrap();
    println!("after: test.txt has {} bytes: {}", fs::metadata(&path).unwrap().len(), text);
    if let Err(e) = truncate_file(&path, 10) {
        eprintln!("Error: {}", e);
    }
    if let Err(e) = truncate_file(&work.join("missing.txt"), 5) {
        eprintln!("Error: {}", e);
    }
    remove_work(&work);
}
