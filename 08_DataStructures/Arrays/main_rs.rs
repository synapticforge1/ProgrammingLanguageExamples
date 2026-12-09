---
[dependencies]
---

fn main() {
    let mut array: Vec<i32> = Vec::new();
    array.push(1);
    array.push(3);
    array[0] = 2;
    println!("{}", array[0]);
}