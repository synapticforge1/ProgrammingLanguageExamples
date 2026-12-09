---
[dependencies]
---
// main.rs
fn main() {
    let s1 = "abracadabra";
    let s2 = "abra";

    println!("{} begins with {}: {}", s1, s2, s1.starts_with(s2));
    println!("{} ends with {}: {}", s1, s2, s1.ends_with(s2));

    if s1.contains(s2) {
        // match_indices returns an iterator of (index, matched_str)
        let indices: Vec<String> = s1.match_indices(s2).map(|(i, _)| i.to_string()).collect();

        print!("{} contains {} at these indices: ", s1, s2);
        println!("{}", indices.join(", "));
    } else {
        println!("{} does not contain {}.", s1, s2);
    }
}
