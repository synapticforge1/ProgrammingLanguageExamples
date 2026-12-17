// Rosetta Code: Variable size/Set - https://rosettacode.org/wiki/Variable_size/Set
// Transliterated from main_go.go (Rosetta Code has no Rust solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Rust has no complex type in std: a complex number is a pair of floats, whose size is the size of the pair.
use std::mem;

fn main() {
    let i = 5;
    let r = '5';
    let f = 5.0;
    let c = (0.0, 5.0); // f64 pair
    println!("i: {} bytes", mem::size_of_val(&i));
    println!("r: {} bytes", mem::size_of_val(&r));
    println!("f: {} bytes", mem::size_of_val(&f));
    println!("c: {} bytes", mem::size_of_val(&c));
    let i_min: i8 = 5;
    let r_min = b'5';
    let f_min = 5.0f32;
    let c_min: (f32, f32) = (0.0, 5.0);
    println!("iMin: {} bytes", mem::size_of_val(&i_min));
    println!("rMin: {} bytes", mem::size_of_val(&r_min));
    println!("fMin: {} bytes", mem::size_of_val(&f_min));
    println!("cMin: {} bytes", mem::size_of_val(&c_min));
}
