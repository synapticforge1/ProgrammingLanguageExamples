// Rosetta Code: Send an unknown method call - https://rosettacode.org/wiki/Send_an_unknown_method_call
// Transliterated from main_py.py (Rosetta Code has no Rust solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Rust has no reflection: the methods are registered by name in a map, and the method is looked up by its run-time name.
use std::collections::HashMap;

struct Example;

impl Example {
    fn foo(&self, x: i32) -> i32 {
        42 + x
    }
}

fn main() {
    let example = Example;
    let mut methods: HashMap<&str, Box<dyn Fn(i32) -> i32>> = HashMap::new();
    methods.insert("foo", Box::new(move |x| example.foo(x)));

    let name = "foo";
    println!("{}", methods[name](5));
}
