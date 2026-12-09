---
[dependencies]
---
use std::fs::File;
use std::io::{Read, Write};

fn format_x(v: f64) -> String {
    if v >= 10.0 {
        format!("{v:.2e}") // e.g., 1.00e+11
    } else {
        format!("{v:.0}") // e.g., 1, 2, 3
    }
}

fn format_y(v: f64) -> String {
    if v >= 10.0 {
        format!("{v:.4e}") // e.g., 3.1623e+05
    } else {
        format!("{v:.4}") // e.g., 1.0000, 1.4142, 1.7321
    }
}

fn write_dat(filename: &str, x: &[f64], y: &[f64]) -> std::io::Result<()> {
    let x_strs: Vec<String> = x.iter().map(|&v| format_x(v)).collect();
    let y_strs: Vec<String> = y.iter().map(|&v| format_y(v)).collect();

    let max_x_len = x_strs.iter().map(|s| s.len()).max().unwrap_or(0);
    let max_y_len = y_strs.iter().map(|s| s.len()).max().unwrap_or(0);

    let mut lines = Vec::new();
    for i in 0..x.len() {
        let line = format!(
            "{:>width$}    {:<width2$}",
            x_strs[i],
            y_strs[i],
            width = max_x_len,
            width2 = max_y_len
        );
        lines.push(line);
    }

    let mut file = File::create(filename)?;
    writeln!(file, "{}", lines.join("\n"))
}

fn main() -> std::io::Result<()> {
    let x = vec![1.0, 2.0, 3.0, 1e11];

    // Fully qualified syntax for sqrt
    let y: Vec<f64> = x.iter().map(|&v| f64::sqrt(v)).collect();

    println!("{:?}", y);

    write_dat("sqrt_rs.dat", &x, &y)?;

    // Check: read and print file content
    let mut content = String::new();
    File::open("sqrt_rs.dat")?.read_to_string(&mut content)?;
    print!("{}", content);

    Ok(())
}
