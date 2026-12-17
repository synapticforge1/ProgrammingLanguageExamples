// Rosetta Code: Variable size/Get - https://rosettacode.org/wiki/Variable_size/Get
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to print the sizes. See ATTRIBUTION.md.
use std::mem;

fn main() {
    // Specify type
    assert_eq!(4, mem::size_of::<i32>());
    println!("i32: {} bytes", mem::size_of::<i32>());
    println!("u8: {} bytes", mem::size_of::<u8>());
    println!("i64: {} bytes", mem::size_of::<i64>());
    println!("f64: {} bytes", mem::size_of::<f64>());
    println!("char: {} bytes", mem::size_of::<char>());
    println!("usize: {} bytes", mem::size_of::<usize>());
    println!("&str: {} bytes", mem::size_of::<&str>());
    println!("String: {} bytes", mem::size_of::<String>());

    // Provide a value
    let arr: [u16; 3] = [1, 2, 3];
    assert_eq!(6, mem::size_of_val(&arr));
    println!("[u16; 3] value: {} bytes", mem::size_of_val(&arr));
}
