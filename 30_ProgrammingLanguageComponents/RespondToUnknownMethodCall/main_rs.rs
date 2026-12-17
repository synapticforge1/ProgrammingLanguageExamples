// Rosetta Code: Respond to an unknown method call - https://rosettacode.org/wiki/Respond_to_an_unknown_method_call
// Transliterated from main_py.py (Rosetta Code has no Rust solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Rust has no method-missing hook: methods live in a table of names, and a name that is not in it is handled by call().
use std::collections::HashMap;

struct Example {
    methods: HashMap<&'static str, fn(&Example)>,
}

impl Example {
    fn new() -> Self {
        let mut methods: HashMap<&'static str, fn(&Example)> = HashMap::new();
        methods.insert("foo", Example::foo);
        methods.insert("bar", Example::bar);
        Example { methods }
    }
    fn foo(&self) {
        println!("this is foo");
    }
    fn bar(&self) {
        println!("this is bar");
    }
    fn call(&self, name: &str, args: &[&str]) {
        match self.methods.get(name) {
            Some(method) => method(self),
            None => {
                println!("tried to handle unknown method {}", name);
                if !args.is_empty() {
                    let comma = if args.len() == 1 { "," } else { "" };
                    println!("it had arguments: ('{}'{})", args.join("', '"), comma);
                }
            }
        }
    }
}

fn main() {
    let example = Example::new();
    example.call("foo", &[]);
    example.call("bar", &[]);
    example.call("grill", &[]);
    example.call("ding", &["dong"]);
}
