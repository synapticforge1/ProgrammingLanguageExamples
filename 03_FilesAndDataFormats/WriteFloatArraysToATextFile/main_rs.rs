---
[dependencies]
---
// Rosetta Code: Write float arrays to a text file - https://rosettacode.org/wiki/Write_float_arrays_to_a_text_file
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_rs/ folder (removed at the end, retrying because Windows can briefly hold a deleted file) and prints only the file's lines, relative to it.
// Changed: writes the task's format (%.3g, a tab, %.5g, no column padding: Rust has no %g, so format_g builds it from {:e}) and no longer prints the y list.
use std::fs::{self, File};
use std::io::{Read, Write};
use std::path::Path;

// Windows can briefly hold a deleted file, so removal retries.
fn remove_work(work: &Path) {
    for _ in 0..50 {
        let _ = fs::remove_dir_all(work);
        if !work.exists() {
            return;
        }
        std::thread::sleep(std::time::Duration::from_millis(20));
    }
    panic!("cannot remove work_rs");
}

// C's %.{prec}g: prec significant digits, trailing zeros dropped, exponent form below 1e-4 or from 10^prec.
fn format_g(v: f64, prec: usize) -> String {
    let e_form = format!("{:.*e}", prec - 1, v);
    let (mant, exp) = e_form.split_once('e').unwrap();
    let exp: i32 = exp.parse().unwrap();
    if exp < -4 || exp >= prec as i32 {
        let mant = if mant.contains('.') {
            mant.trim_end_matches('0').trim_end_matches('.')
        } else {
            mant
        };
        format!("{}e{}{:02}", mant, if exp < 0 { '-' } else { '+' }, exp.abs())
    } else {
        let fixed = format!("{:.*}", (prec as i32 - 1 - exp) as usize, v);
        if fixed.contains('.') {
            fixed.trim_end_matches('0').trim_end_matches('.').to_string()
        } else {
            fixed
        }
    }
}

fn write_dat(filename: &Path, x: &[f64], y: &[f64]) -> std::io::Result<()> {
    let mut file = File::create(filename)?;
    for i in 0..x.len() {
        writeln!(file, "{}\t{}", format_g(x[i], 3), format_g(y[i], 5))?;
    }
    Ok(())
}

fn main() -> std::io::Result<()> {
    let work = std::env::current_dir()?.join("work_rs");
    remove_work(&work);
    fs::create_dir_all(&work)?;
    let path = work.join("sqrt.dat");

    let x = vec![1.0, 2.0, 3.0, 1e11];

    // Fully qualified syntax for sqrt
    let y: Vec<f64> = x.iter().map(|&v| f64::sqrt(v)).collect();

    write_dat(&path, &x, &y)?;

    // Check: read and print file content
    let mut content = String::new();
    File::open(&path)?.read_to_string(&mut content)?;
    print!("{}", content);

    remove_work(&work);
    Ok(())
}
