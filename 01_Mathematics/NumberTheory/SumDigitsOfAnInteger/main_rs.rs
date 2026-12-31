---
[dependencies]
---
// Rosetta Code: Sum digits of an integer - https://rosettacode.org/wiki/Sum_digits_of_an_integer
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn sum_digits(num: i64, base: u64) -> Option<u64> {
    // Check if base is at least 2
    if base < 2 {
        eprintln!("Error: base must be at least 2");
        return None;
    }

    let mut abs_num = num.abs() as u64;
    let mut sum = 0;

    while abs_num >= base {
        let rem = abs_num % base;
        abs_num /= base; // Integer division in Rust
        sum += rem;
    }

    Some(sum + abs_num)
}

fn main() {
    // Use .unwrap_or_default() or handle the Option to print values
    println!("{:?}", sum_digits(1, 10).unwrap());
    println!("{:?}", sum_digits(12345, 10).unwrap());
    println!("{:?}", sum_digits(-123045, 10).unwrap());

    // Rust handles hex literals (0xfe) as integers automatically
    println!("{:?}", sum_digits(0xfe, 16).unwrap());
    println!("{:?}", sum_digits(0xf0e, 16).unwrap());
}
