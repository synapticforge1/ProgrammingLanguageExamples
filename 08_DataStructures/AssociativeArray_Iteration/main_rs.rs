---
[dependencies]
indexmap = "2.13.0"
---
// Rosetta Code: Associative array/Iteration - https://rosettacode.org/wiki/Associative_array/Iteration
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// You would add `indexmap = "2.0"` to your [dependencies] in Cargo.toml
use indexmap::IndexMap;

fn main() {
    // IndexMap is used here instead of HashMap to preserve insertion order
    let mut my_dict: IndexMap<&str, i32> = IndexMap::new();

    my_dict.insert("hello", 13); //
    my_dict.insert("world", 31); //
    my_dict.insert("!", 71);     //

    // Iterating over key-value pairs
    // This will now always print "hello", then "world", then "!"
    for (key, value) in &my_dict {
        println!("key = {key}, value = {value}");
    }

    // Iterating over keys
    for key in my_dict.keys() {
        println!("key = {key}");
    }

    // Iterating over keys again, from the pairs (the Python version shows both forms)
    for (key, _) in &my_dict {
        println!("key = {key}");
    }

    // Iterating over values
    for value in my_dict.values() {
        println!("value = {value}");
    }
}