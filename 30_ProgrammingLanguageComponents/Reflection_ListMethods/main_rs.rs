---
[dependencies]
---
#![allow(dead_code)]
#![allow(non_snake_case)]

// A Trait defines a common interface for "Self-Inspection"
trait Inspectable {
    fn get_methods(&self) -> Vec<(&'static str, &'static str)>;
}

struct MySuperClass;

impl MySuperClass {
    // #[no_mangle] keeps the symbol name "mySuperClassMethod" in the binary
    #[no_mangle]
    pub fn mySuperClassMethod(&self) {}
}

pub struct MyClass {
    base: MySuperClass,
}

impl MyClass {
    pub fn new() -> Self {
        MyClass { base: MySuperClass }
    }

    #[no_mangle]
    pub fn myPublicMethod(&self) {}

    #[no_mangle]
    pub fn myInternalMethod(&self) {}

    #[no_mangle]
    pub fn myProtectedMethod(&self) {}

    #[no_mangle]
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
