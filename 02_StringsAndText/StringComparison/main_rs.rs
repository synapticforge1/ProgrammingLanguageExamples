---
[dependencies]
---
use std::any::type_name;
use std::fmt::Display;

fn format_val<T: Display + ?Sized>(value: &T, is_string: bool) -> String {
    if is_string {
        format!("'{}'", value)
    } else {
        format!("{}", value)
    }
}

fn print_type_of<T>(_: &T) -> &'static str {
    type_name::<T>()
}

fn compare<T>(a: T, b: T)
where
    T: PartialOrd + PartialEq + Display + Copy,
{
    // In Rust, we check if the type name contains "str" or "String"
    // to mimic your TypeScript format function's logic.
    let a_is_str = print_type_of(&a).contains("str");

    println!(
        "\n{} is of type {} and {} is of type {}",
        format_val(&a, a_is_str),
        print_type_of(&a),
        format_val(&b, a_is_str),
        print_type_of(&b)
    );

    if a < b {
        println!(
            "{} is strictly less than {}",
            format_val(&a, a_is_str),
            format_val(&b, a_is_str)
        );
    }
    if a <= b {
        println!(
            "{} is less than or equal to {}",
            format_val(&a, a_is_str),
            format_val(&b, a_is_str)
        );
    }
    if a > b {
        println!(
            "{} is strictly greater than {}",
            format_val(&a, a_is_str),
            format_val(&b, a_is_str)
        );
    }
    if a >= b {
        println!(
            "{} is greater than or equal to {}",
            format_val(&a, a_is_str),
            format_val(&b, a_is_str)
        );
    }
    if a == b {
        println!(
            "{} is equal to {}",
            format_val(&a, a_is_str),
            format_val(&b, a_is_str)
        );
    }
    if a != b {
        println!(
            "{} is not equal to {}",
            format_val(&a, a_is_str),
            format_val(&b, a_is_str)
        );
    }

    // Rust doesn't have a '===' operator.
    // '==' for most types checks structural equality (value).
    // For pointers, you'd use std::ptr::eq, but for primitives, == is the standard.
    if a == b {
        println!(
            "{} has structural equality with {}",
            format_val(&a, a_is_str),
            format_val(&b, a_is_str)
        );
    }
    if a != b {
        println!(
            "{} has negated structural equality with {}",
            format_val(&a, a_is_str),
            format_val(&b, a_is_str)
        );
    }
}

fn main() {
    compare("YUP", "YUP");
    compare("BALL", "BELL");

    // Note: In Rust, you cannot compare a String to an Integer directly like '24' == 24.
    // Both arguments must be the same type.
    compare("24", "123");
    compare(24, 123);

    // Rust treats 5.0 (f64) and 5 (i32) as different types.
    // To compare them, you must cast one explicitly.
    compare(5.0, 5.0);
}
