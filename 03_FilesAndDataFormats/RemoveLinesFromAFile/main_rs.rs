---
[dependencies]
---
use std::env;
use std::fs;
use std::path::{Path, PathBuf};
use std::io::{self};

fn remove_lines(path: &Path, start_line: usize, num_lines: usize) -> io::Result<()> {
    if !path.exists() {
        println!("{:?} does not exist", path);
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
        println!("{:?} does not exist", path);
        return Ok(());
    }

    let content = fs::read_to_string(path)?;
    println!("\nContents of {:?} {}:", path, message);
    println!("{}", content);
    Ok(())
}

fn main() -> io::Result<()> {
    let args: Vec<String> = env::args().collect();
    let target_name = "./rsc/input_rs.txt";
    
    // 1. Start at the directory where the code was compiled
    let manifest_dir = PathBuf::from(env!("CARGO_MANIFEST_DIR"));
    
    // 2. Walk upwards until we find the file or hit the root
    let mut file_path = manifest_dir.join(target_name);
    let mut current_dir = Some(manifest_dir.as_path());

    while let Some(dir) = current_dir {
        let check_path = dir.join(target_name);
        if check_path.exists() {
            file_path = check_path;
            break;
        }
        current_dir = dir.parent();
    }

    // 3. Override if a specific path was provided via CLI
    let final_path = if args.len() > 1 && args[1] != "run" && !args[1].starts_with('-') {
        PathBuf::from(&args[1])
    } else {
        file_path
    };

    println!("Final target path: {:?}", final_path);

    print_file(&final_path, "before removal")?;
    // logic matches parameters from the provided source
    remove_lines(&final_path, 2, 3)?;
    print_file(&final_path, "after removal of 3 lines starting from the second")?;
    
    Ok(())
}