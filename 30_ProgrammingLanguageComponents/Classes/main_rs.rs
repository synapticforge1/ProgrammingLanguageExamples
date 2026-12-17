// Rosetta Code: Classes - https://rosettacode.org/wiki/Classes
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
struct MyClass {
    variable: i32, // member variable = instance variable
}

impl MyClass {
    // member function = method, with its implementation
    fn some_method(&mut self) {
        self.variable = 1;
    }

    // constructor, with its implementation
    fn new() -> MyClass {
        // Here could be more code.
        MyClass { variable: 0 }
    }
}

// The shared second class: a name, a gender and an age.
struct MyOtherClass {
    name: String,
    gender: String,
    age: String,
}

impl MyOtherClass {
    fn new(name: &str, gender: Option<&str>, age: Option<u32>) -> MyOtherClass {
        MyOtherClass {
            name: name.to_string(),
            gender: gender.unwrap_or("Male").to_string(),
            age: age.map_or("-".to_string(), |a| a.to_string()),
        }
    }
}

fn main() {
    // Create an instance in the stack.
    let mut instance = MyClass::new();

    // Create an instance in the heap.
    let mut p_instance = Box::new(MyClass::new());

    // Invoke method on both instances,
    instance.some_method();
    p_instance.some_method();
    assert_eq!(instance.variable + p_instance.variable, 2);

    let person1 = MyOtherClass::new("John", None, None);
    println!("Name: {}\tGender: {}\tAge: {}", person1.name, person1.gender, person1.age);
    println!();

    let person2 = MyOtherClass::new("Jane", Some("Female"), Some(23));
    println!("Name: {}\tGender: {}\tAge: {}", person2.name, person2.gender, person2.age);
}
