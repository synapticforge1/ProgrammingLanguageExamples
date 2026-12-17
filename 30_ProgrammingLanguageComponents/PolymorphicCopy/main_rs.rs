// Rosetta Code: Polymorphic copy - https://rosettacode.org/wiki/Polymorphic_copy
// Transliterated from main_py.py (Rosetta Code has no Rust solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Replaces the delta_bearing placeholder (D17). Rust has no inheritance: T, S1 and S2 are three structs that
// implement one trait, and clone_box() copies the object behind a Box<dyn Speaker>.
use std::cell::RefCell;
use std::rc::Rc;

trait Speaker {
    fn classname(&self) -> &'static str;
    fn speak(&self);
    fn set_value(&mut self, v: &str);
    fn clone_box(&self) -> Box<dyn Speaker>;
}

#[derive(Clone)]
struct T {
    my_value: String,
}

#[derive(Clone)]
struct S1 {
    my_value: String,
}

#[derive(Clone)]
struct S2 {
    my_value: String,
}

macro_rules! speaker {
    ($t:ident, $name:expr, $word:expr) => {
        impl Speaker for $t {
            fn classname(&self) -> &'static str {
                $name
            }
            fn speak(&self) {
                println!("{} {} {}", self.classname(), $word, self.my_value);
            }
            fn set_value(&mut self, v: &str) {
                self.my_value = v.to_string();
            }
            fn clone_box(&self) -> Box<dyn Speaker> {
                Box::new(self.clone())
            }
        }
    };
}

speaker!(T, "T", "Hello");
speaker!(S1, "S1", "Meow");
speaker!(S2, "S2", "Woof");

fn main() {
    let init = || "I'm a T.".to_string();
    // Rc<RefCell<..>> is a shared reference: "u = b" makes u and b the same object, a clone makes a new one.
    let new = |o: Box<dyn Speaker>| Rc::new(RefCell::new(o));
    println!("creating initial objects of types S1, S2, and T");
    let a = new(Box::new(S1 { my_value: init() }));
    a.borrow_mut().set_value("Green");
    a.borrow().speak();

    let b = new(Box::new(S2 { my_value: init() }));
    b.borrow_mut().set_value("Blue");
    b.borrow().speak();

    let mut u = new(Box::new(T { my_value: init() }));
    u.borrow_mut().set_value("Purple");
    u.borrow().speak();

    println!("Making copy of a as u, colors and types should match");
    u = new(a.borrow().clone_box());
    u.borrow().speak();
    a.borrow().speak();
    println!("Assigning new color to u, A's color should be unchanged.");
    u.borrow_mut().set_value("Orange");
    u.borrow().speak();
    a.borrow().speak();

    println!("Assigning u to reference same object as b, colors and types should match");
    u = Rc::clone(&b);
    u.borrow().speak();
    b.borrow().speak();
    println!("Assigning new color to u. Since u,b references same object b's color changes as well");
    u.borrow_mut().set_value("Yellow");
    u.borrow().speak();
    b.borrow().speak();
}
