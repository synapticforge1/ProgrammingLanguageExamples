---
[dependencies]
---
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
}
