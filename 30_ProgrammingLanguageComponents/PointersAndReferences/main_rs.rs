// Rosetta Code: Pointers and references - https://rosettacode.org/wiki/Pointers_and_references
// Transliterated from main_py.py (Rosetta Code has no Rust solution; the old main_rs.rs was a placeholder). Task text: GFDL 1.3. See ATTRIBUTION.md.
use std::rc::Rc;
use std::cell::RefCell;

struct Cell {
    value: i32,
}

fn foo(s: &str) {
    println!("{}", s);
}

fn main() {
    let d = Box::new(Cell { value: 10 });
    println!("{}", d.value);

    let b: Vec<fn(&str)> = vec![foo]; // a function pointer in a vector
    b[0]("foo");

    let mut var = 3;
    let mut other = 7;
    let pointer: &mut i32 = &mut var; // a mutable reference
    println!("var = {}, *pointer = {}", *pointer, *pointer);
    *pointer = 42;
    println!("after *pointer = 42: var = {}", var);
    let pointer: &mut i32 = &mut other;
    println!("pointer rebound to other: *pointer = {}", *pointer);

    let array = [1, 2, 3, 7];
    let p: *const i32 = array.as_ptr();
    let v = unsafe { *p.add(3) }; // raw pointer arithmetic needs unsafe
    println!("element 4 through an array pointer: {}", v);

    let x = Rc::new(RefCell::new(Cell { value: 0 }));
    let alias = Rc::clone(&x);
    x.borrow_mut().value = 5;
    println!("alias of an object sees the change: {}", alias.borrow().value);

    let arr = Rc::new(RefCell::new(vec![1, 2, 3]));
    let same = Rc::clone(&arr);
    arr.borrow_mut()[0] = 99;
    let copy = arr.borrow().clone();
    arr.borrow_mut()[1] = 77;
    let show = |v: &Vec<i32>| v.iter().map(|n| n.to_string()).collect::<Vec<_>>().join(" ");
    println!("arr = {}, alias = {}, copy = {}", show(&arr.borrow()), show(&same.borrow()), show(&copy));

    let null: Option<&i32> = None; // a safe reference cannot be null: Option is the null pointer
    println!("pointer is null: {}", null.is_none());
}
