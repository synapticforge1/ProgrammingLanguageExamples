---
[dependencies]
---
// Rosetta Code: Remove lines from a file - https://rosettacode.org/wiki/Remove_lines_from_a_file
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D82): works on a copy of rsc/input_original.txt in a fresh work_rs/ folder (removed at the end), prints the name input.txt and no path, so the example folder stays unchanged. Retries removal (Windows can briefly hold a deleted file).
use std::env;
use std::fs;
use std::path::{Path, PathBuf};
use std::io::{self};

fn remove_work(work: &Path) -> io::Result<()> {
    for _ in 0..50 {
        let _ = fs::remove_dir_all(work);
        if !work.exists() {
            return Ok(());
        }
        std::thread::sleep(std::time::Duration::from_millis(20));
    }
    Err(io::Error::new(io::ErrorKind::Other, "cannot remove work folder"))
}

fn name_of(path: &Path) -> String {
    path.file_name().unwrap().to_string_lossy().into_owned()
}

fn remove_lines(path: &Path, start_line: usize, num_lines: usize) -> io::Result<()> {
    if !path.exists() {
        println!("{} does not exist", name_of(path));
        return Ok(());
    }

    let content = fs::read_to_string(path)?;
    let mut lines: Vec<String> = content.lines().map(String::from).collect();
    let size = lines.len();

    if start_line > size {
        println!("The starting line is beyond the length of the file");
        return Ok(());
    }

    let mut n = num_lines;
    if start_line + num_lines - 1 > size {
        println!("Attempting to remove some lines which are beyond the end of the file");
        n = size - start_line + 1;
    }

    for _ in 0..n {
        if start_line - 1 < lines.len() {
            lines.remove(start_line - 1);
        }
    }

    fs::write(path, lines.join("\n"))?;
    Ok(())
}

fn print_file(path: &Path, message: &str) -> io::Result<()> {
    if !path.exists() {
        println!("{} does not exist", name_of(path));
        return Ok(());
    }

    let content = fs::read_to_string(path)?;
    println!("\nContents of {} {}:", name_of(path), message);
    println!("{}", content);
    Ok(())
}

fn main() -> io::Result<()> {
    let args: Vec<String> = env::args().collect();

    // Work on a copy in a fresh work_rs/ folder (D82), unless a path is given on the command line
    let work = PathBuf::from("work_rs");
    let mut final_path = work.join("input.txt");
    let use_arg = args.len() > 1 && args[1] != "run" && !args[1].starts_with('-');
    if use_arg {
        final_path = PathBuf::from(&args[1]);
    } else {
        remove_work(&work)?;
        fs::create_dir_all(&work)?;
        fs::copy("rsc/input_original.txt", &final_path)?;
    }

    print_file(&final_path, "before removal")?;
    // logic matches parameters from the provided source
    remove_lines(&final_path, 2, 3)?;
    print_file(&final_path, "after removal of 3 lines starting from the second")?;

    if !use_arg {
        remove_work(&work)?;
    }
    Ok(())
}
