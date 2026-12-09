---
[dependencies]
---
fn main() {
    let input = vec!["abc", "ABC", "123"];

    let result: String = (0..input.len())
        .map(|i| {
            input
                .iter()
                .filter_map(|s| s.chars().nth(i))
                .collect::<String>()
        })
        .collect::<Vec<String>>()
        .join("\n");

    println!("{}", result);
}
