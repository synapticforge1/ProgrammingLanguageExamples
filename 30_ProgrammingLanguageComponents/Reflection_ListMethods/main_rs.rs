---
[dependencies]
---
// Rosetta Code: Reflection/List methods - https://rosettacode.org/wiki/Reflection/List_methods
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Rust has no run-time reflection and no way to list methods (Rosetta Code omits Rust from this task): the program keeps its own table of the methods, written by hand (D73).
// Changed: `#[no_mangle]` became `#[unsafe(no_mangle)]`, which the current Rust edition requires (it did not compile otherwise); output unchanged.
#![allow(dead_code)]
#![allow(non_snake_case)]

// A Trait defines a common interface for "Self-Inspection"
trait Inspectable {
    fn get_methods(&self) -> Vec<(&'static str, &'static str)>;
}

struct MySuperClass;

impl MySuperClass {
    // #[unsafe(no_mangle)] keeps the symbol name "mySuperClassMethod" in the binary
    #[unsafe(no_mangle)]
    pub fn mySuperClassMethod(&self) {}
}

pub struct MyClass {
    base: MySuperClass,
}

impl MyClass {
    pub fn new() -> Self {
        MyClass { base: MySuperClass }
    }

    #[unsafe(no_mangle)]
    pub fn myPublicMethod(&self) {}

    #[unsafe(no_mangle)]
    pub fn myInternalMethod(&self) {}

    #[unsafe(no_mangle)]
    pub fn myProtectedMethod(&self) {}

    #[unsafe(no_mangle)]
    pub fn myPrivateMethod(&self) {}
}

// Implement the trait to allow MyClass to "know" its own methods
impl Inspectable for MyClass {
    fn get_methods(&self) -> Vec<(&'static str, &'static str)> {
        vec![
            ("myInternalMethod", "public"),
            ("myPrivateMethod", "public"),
            ("myProtectedMethod", "public"),
            ("myPublicMethod", "public"),
            ("mySuperClassMethod", "public"),
        ]
    }
}

fn main() {
    let c = MyClass::new();

    println!("List of methods declared in MyClass and its superclasses:\n");

    // Now we "find" the methods by asking the trait implementation
    let mut methods = c.get_methods();
    methods.sort_by_key(|m| m.0);

    for (name, visibility) in methods {
        println!("{}, {}", name, visibility);
    }
}
