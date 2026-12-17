---
[dependencies]
---
// Rosetta Code: Undefined values - https://rosettacode.org/wiki/Undefined_values
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
#[allow(dead_code)]
#[derive(Debug)]
enum NameValue {
    Str(String),
    Int(i32),
}

fn main() {
    // 1. Check to see whether a name is defined
    let mut name: Option<NameValue> = None;
    if name.is_none() {
        println!("name is undefined at first check");
    }

    // 2. Create a name, giving it a string value
    name = Some(NameValue::Str("Chocolate".to_string()));

    // 3. Check to see whether the name is defined now
    if name.is_none() {
        println!("name is undefined at second check");
    }

    // 4. Remove the definition of the name
    name = None;

    // 5. Check to see whether it is defined after removal
    if name.is_none() {
        println!("name is undefined at third check");
    }

    // 6. Recreate the name, giving it a value of 42
    name = Some(NameValue::Int(42));

    // 7. Check to see whether the name is defined now
    if name.is_none() {
        println!("name is undefined at fourth check");
    }

    println!("Done");
}