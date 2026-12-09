struct MyClass;

impl MyClass {
    fn instance_method(&self, s: &str) {
        println!("{}", s);
    }

    fn static_method(s: &str) {
        println!("{}", s);
    }
}

fn main() {
    let mc = MyClass;
    mc.instance_method("Hello instance world!");
    MyClass::static_method("Hello static world!");
}