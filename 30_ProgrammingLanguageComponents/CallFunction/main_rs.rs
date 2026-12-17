// Rosetta Code: Call a function - https://rosettacode.org/wiki/Call_a_function
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Adapted: the RC solution only shows calls; the functions of the shared program are defined and called the same way.
// Rust has no optional or named arguments and no variadic functions: Option, a default value and a slice stand in.
fn fun1() {
    println!("No arguments");
}

fn fun2(i: i32) {
    println!("One argument = {}", i);
}

fn fun3(i: i32, j: Option<i32>) {
    println!("One required argument = {}, one optional argument = {}", i, j.unwrap_or(0));
}

fn fun4(v: &[i32]) {
    println!("Variable number of arguments = {:?}", v);
}

fn fun5(i: i32) -> i32 {
    i * i
}

fn fun6(i: i32, f: fn(i32) -> i32) -> i32 {
    f(i)
}

fn fun7(i: i32) -> f64 {
    i as f64 / 2.0
}

fn fun8(x: &str) -> impl Fn(&str) -> String {
    let x = x.to_string();
    move |y| format!("{} {}", x, y)
}

fn main() {
    fun1(); // no arguments
    fun2(2); // fixed number of arguments, one here
    fun3(3, None); // optional argument, default value used here
    fun4(&[4, 5, 6]); // variable number of arguments
    fun3(7, Some(8)); // Rust has no named arguments
    let b = false;
    if b {
        fun1();
    } else {
        fun2(9); // statement context
    }
    println!("{}", 1 + fun6(4, fun5) + 3); // first class context within an expression
    println!("{}", fun5(5)); // obtaining return value
    println!("{}", 2.6_f64.round()); // built-in and user-defined functions are called alike
    fun1(); // calling a subroutine (returns the unit type)
    println!("{}", fun7(11)); // calling function with a return type of f64
    println!("{}", fun8("Hello")("world")); // partial application by closure
}
