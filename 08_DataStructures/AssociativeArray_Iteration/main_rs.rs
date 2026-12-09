---
[dependencies]
indexmap = "2.13.0"
---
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

    // Iterating over values
    for value in my_dict.values() {
        println!("value = {value}");
    }
}