use std::mem;

fn main() {
    let i = 5;
    let r = '5';
    let f = 5.0;
    println!("i: {} bytes", mem::size_of_val(&i));
    println!("r: {} bytes", mem::size_of_val(&r));
    println!("f: {} bytes", mem::size_of_val(&f));
    let i_min: i8 = 5;
    let r_min = '5' as u8;
    let f_min = 5.0f32;
    println!("iMin: {} bytes", mem::size_of_val(&i_min));
    println!("rMin: {} bytes", mem::size_of_val(&r_min));
    println!("fMin: {} bytes", mem::size_of_val(&f_min));
}


