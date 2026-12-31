---
[dependencies]
---
// Rosetta Code: Sum and product of an array - https://rosettacode.org/wiki/Sum_and_product_of_an_array
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn calculate_product(numbers: &[i32]) -> i32 {
    let mut product = 1;
    for &num in numbers {
        product *= num;
    }
    product
}

fn main() {
    let numbers = vec![1, 2, 3, 4];

    // .iter().sum() is the idiomatic way to reduce for addition
    let total: i32 = numbers.iter().sum();

    let product = calculate_product(&numbers);

    println!("{}", total);
    println!("{}", product);
}
