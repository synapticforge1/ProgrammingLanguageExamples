---
[dependencies]
---
// Rosetta Code: Y combinator - https://rosettacode.org/wiki/Y_combinator
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
use std::rc::Rc;

// We use Rc (Reference Counting) to share the function pointers
// without fighting the borrow checker over lifetimes.
type Func<T, R> = Rc<dyn Fn(T) -> R>;

struct RecursiveFunc<T, R>(Rc<dyn Fn(&RecursiveFunc<T, R>) -> Func<T, R>>);

fn y<T: 'static, R: 'static>(
    f: impl Fn(Func<T, R>) -> Func<T, R> + 'static
) -> Func<T, R> {
    let f = Rc::new(f);
    
    let rec = RecursiveFunc(Rc::new(move |r| {
        let f_inner = Rc::clone(&f);
        let r_inner = RecursiveFunc(Rc::clone(&r.0));
        
        f_inner(Rc::new(move |x| (r_inner.0)(&r_inner)(x)))
    }));

    (rec.0)(&rec)
}

fn main() {
    // Factorial Logic
    let fac = |f: Func<i32, i32>| -> Func<i32, i32> {
        Rc::new(move |x| if x <= 1 { 1 } else { x * f(x - 1) })
    };

    // Fibonacci Logic
    let fib = |f: Func<i32, i32>| -> Func<i32, i32> {
        Rc::new(move |x| if x <= 2 { 1 } else { f(x - 1) + f(x - 2) })
    };

    print!("Factorial(1..10)   : ");
    for i in 1..=10 {
        print!("{}  ", y(fac)(i));
    }

    print!("\nFibonacci(1..10)   : ");
    for i in 1..=10 {
        print!("{}  ", y(fib)(i));
    }
    println!();
}