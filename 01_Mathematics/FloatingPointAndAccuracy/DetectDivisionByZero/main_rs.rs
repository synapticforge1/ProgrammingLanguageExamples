---
[dependencies]
---
fn div_check(x: f64, y: f64) -> Result<f64, String> {
    if y == 0.0 {
        Err("Attempt to divide by zero".to_string())
    } else {
        Ok(x / y)
    }
}

fn main() {
    match div_check(0.0, 40.0) {
        Ok(result) => println!("{}", result),
        Err(msg) => println!("{}", msg),
    }
    match div_check(40.0, 0.0) {
        Ok(result) => println!("{}", result),
        Err(msg) => println!("{}", msg),
    }
}