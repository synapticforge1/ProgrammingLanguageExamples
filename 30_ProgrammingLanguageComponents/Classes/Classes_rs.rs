struct MyClass {
    name1: i32,
    // name2 is associated with the type, not instances of the type
}

impl MyClass {
    // Static (associated) variable, not tied to an instance
    const name2: i32 = 2;

    fn new() -> MyClass {
        MyClass { name1: 0 }
    }

    fn some_method(&mut self) {
        self.name1 = 1;
        unsafe {
            MyClass::name2 = 3;
        }
    }
}

struct MyOtherClass {
    name: String,
    gender: String,
    age: Option<i32>,
    // count is associated with the type, not instances of the type
}

impl MyOtherClass {
    // Static (associated) variable, not tied to an instance
    const count: i32 = 0;

    fn new(name: &str, gender: Option<&str>, age: Option<i32>) -> MyOtherClass {
        let gender = gender.unwrap_or("Male");
        unsafe {
            MyOtherClass::count += 1;
        }
        MyOtherClass {
            name: name.to_string(),
            gender: gender.to_string(),
            age,
        }
    }
}

impl Drop for MyOtherClass {
    fn drop(&mut self) {
        unsafe {
            MyOtherClass::count -= 1;
        }
    }
}

fn main() {
    let myclass = MyClass::new();
    let person1 = MyOtherClass::new("John", None, None);
    println!("Name: {}\tGender: {}\tAge: {}", person1.name, person1.gender, person1.age.unwrap_or("-".to_string()));
    println!();
    let person2 = MyOtherClass::new("Jane", Some("Female"), Some(23));
    println!("Name: {}\tGender: {}\tAge: {}", person2.name, person2.gender, person2.age.unwrap_or("-".to_string()));
}