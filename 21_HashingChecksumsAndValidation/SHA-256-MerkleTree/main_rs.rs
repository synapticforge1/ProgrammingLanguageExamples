---
[dependencies]
clap = { version = "4.5", features = ["derive"] } 
sha2 = "0.10"
hex = "0.4"
---
// Rosetta Code: SHA-256 Merkle tree - https://rosettacode.org/wiki/SHA-256_Merkle_tree
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
use clap::Parser;
use sha2::{Digest, Sha256};
use std::io::{self, Read};
use std::fs::File;
use std::path::Path;

#[derive(Parser)]
struct Cli {
    /// Collect all arguments to prevent "unexpected argument" errors
    #[arg(trailing_var_arg = true, allow_hyphen_values = true)]
    args: Vec<String>,

    #[arg(long, default_value_t = 1024)]
    block_size: usize,
}

fn main() -> io::Result<()> {
    let cli_args = Cli::parse();
    
    // Determine the input source:
    // We check if the first argument exists and is NOT a script file.
    let mut reader: Box<dyn Read> = if let Some(first_arg) = cli_args.args.first() {
        let path = Path::new(first_arg);
        if path.exists() && path.is_file() && !first_arg.ends_with(".rs") {
            Box::new(File::open(path)?)
        } else {
            // If the file doesn't exist or it's just the script path, use default
            Box::new(File::open("rsc/title.png")?)
        }
    } else {
        // No arguments provided: the task's rsc/title.png
        Box::new(File::open("rsc/title.png")?)
    };

    let mut stack: Vec<(u32, Vec<u8>)> = Vec::new();
    let mut buffer = vec![0u8; cli_args.block_size];

    loop {
        let n = reader.read(&mut buffer)?;
        if n == 0 { break; }

        let hash = Sha256::digest(&buffer[..n]).to_vec();
        stack.push((0, hash));

        // Merkle Tree logic: combine adjacent pairs at the same level
        while stack.len() >= 2 && stack[stack.len() - 2].0 == stack.last().unwrap().0 {
            let b = stack.pop().unwrap();
            let a = stack.pop().unwrap();
            let mut hasher = Sha256::new();
            hasher.update(&a.1);
            hasher.update(&b.1);
            stack.push((a.0 + 1, hasher.finalize().to_vec()));
        }
    }

    // Final reduction of the stack across different levels
    while stack.len() > 1 {
        let b = stack.pop().unwrap();
        let a = stack.pop().unwrap();
        let mut hasher = Sha256::new();
        hasher.update(&a.1);
        hasher.update(&b.1);
        stack.push((a.0.max(b.0) + 1, hasher.finalize().to_vec()));
    }

    if let Some(root) = stack.first() {
        println!("{}", hex::encode(&root.1));
    }
    Ok(())
}
