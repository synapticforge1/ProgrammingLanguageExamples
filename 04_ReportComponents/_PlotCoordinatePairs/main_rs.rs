#! rsxtk csrun
---
[dependencies]
---
// Rosetta Code: Plot coordinate pairs - https://rosettacode.org/wiki/Plot_coordinate_pairs
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D16): plots the task's data and writes plot.svg instead of opening a wry window.
use std::fs;

fn main() {
    // 1. Generate Data (y held as integer tenths so all arithmetic is integer)
    let x_data: Vec<i32> = (0..10).collect();
    let y_data: Vec<i32> = vec![27, 28, 314, 381, 580, 762, 1005, 1300, 1493, 1800];

    // 2. Prepare the SVG
    let px: Vec<i32> = x_data.iter().map(|x| 40 + 36 * x).collect();
    let py: Vec<i32> = y_data.iter().map(|y| 260 - (y * 12 + 50) / 100).collect();

    let mut lines: Vec<String> = vec![
        "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"400\" height=\"300\" viewBox=\"0 0 400 300\">".to_string(),
        "<rect width=\"400\" height=\"300\" fill=\"white\"/>".to_string(),
        "<line x1=\"40\" y1=\"260\" x2=\"380\" y2=\"260\" stroke=\"black\"/>".to_string(),
        "<line x1=\"40\" y1=\"260\" x2=\"40\" y2=\"20\" stroke=\"black\"/>".to_string(),
    ];
    for x in &x_data {
        lines.push(format!("<text x=\"{}\" y=\"276\" font-size=\"11\" text-anchor=\"middle\">{}</text>", 40 + 36 * x, x));
    }
    for v in (0..=200).step_by(50) {
        lines.push(format!("<text x=\"34\" y=\"{}\" font-size=\"11\" text-anchor=\"end\">{}</text>", 260 - v * 12 / 10 + 4, v));
    }
    let points: Vec<String> = px.iter().zip(&py).map(|(a, b)| format!("{},{}", a, b)).collect();
    lines.push(format!("<polyline fill=\"none\" stroke=\"blue\" points=\"{}\"/>", points.join(" ")));
    for (a, b) in px.iter().zip(&py) {
        lines.push(format!("<circle cx=\"{}\" cy=\"{}\" r=\"3\" fill=\"red\"/>", a, b));
    }
    lines.push("</svg>".to_string());

    // 3. Output
    fs::write("plot.svg", lines.join("\n") + "\n").unwrap();
    println!("Wrote plot.svg with {} points", x_data.len());
}
