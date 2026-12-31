---
[dependencies]
---
// Rosetta Code: Sum of squares - https://rosettacode.org/wiki/Sum_of_squares
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D5): added the empty vector (the task requires 0 for it) as a fourth line.
fn main() {
    let nums = vec![1, 2, 3, 4, 5];

    // Approach 1: Using fold (The direct equivalent of reduce)
    let result1 = nums.iter().fold(0, |sum, x| sum + x * x);
    println!("{}", result1);

    // Approach 2: Using map and sum (More idiomatic Rust)
    let result2: i32 = nums.iter().map(|x| x * x).sum();
    println!("{}", result2);

    // Approach 3: Using pow (Equivalent to Math.pow)
    let result3: i32 = nums.iter().map(|x| x.pow(2)).sum();
    println!("{}", result3);

    // The task: a zero-length vector gives 0
    let empty: Vec<i32> = vec![];
    let result4: i32 = empty.iter().map(|x| x * x).sum();
    println!("{}", result4);
}
