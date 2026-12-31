---
[dependencies]
---
// Rosetta Code: Golden ratio/Convergence - https://rosettacode.org/wiki/Golden_ratio/Convergence
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D74): phi and the error are rounded to 14 significant digits (fmt), written like Python's repr (the exponent has two digits), so every language prints the same digits.
// 14 significant digits (D74; the values here are never exact ties), in the form of Python's repr
fn fmt(x: f64) -> String {
    let s = format!("{:.13e}", x);
    let (m, e) = s.split_once('e').unwrap();
    let e: i32 = e.parse().unwrap();
    if e < -4 || e >= 16 {
        let m = if m.contains('.') { m.trim_end_matches('0').trim_end_matches('.') } else { m };
        format!("{}e{}{:02}", m, if e < 0 { '-' } else { '+' }, e.abs())
    } else {
        format!("{:?}", s.parse::<f64>().unwrap())
    }
}

fn main() {
    let mut old_phi: f64 = 1.0;
    let mut phi: f64;
    let mut iters = 0;
    let limit: f64 = 1e-5;
    loop {
        phi = 1.0 + 1.0 / old_phi;
        iters += 1;
        if (phi - old_phi).abs() <= limit {
            break;
        }
        old_phi = phi;
    }

    println!("Final value of phi : {}", fmt(phi));
    let actual_phi = (1.0 + 5.0_f64.sqrt()) / 2.0;
    println!("Number of iterations : {}", iters);
    println!("Error (approx) : {}", fmt(phi - actual_phi));
}
