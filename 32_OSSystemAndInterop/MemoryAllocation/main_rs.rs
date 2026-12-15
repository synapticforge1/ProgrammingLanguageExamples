// Rosetta Code: Memory allocation - https://rosettacode.org/wiki/Memory_allocation
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
use std::alloc::{alloc, alloc_zeroed, dealloc, realloc, Layout};

fn main() {
    // we have to use `unsafe` here because we dereference raw pointers
    unsafe {
        let layout = Layout::array::<i32>(10).unwrap();
        let ptr = alloc(layout) as *mut i32;
        let mut sum = 0;
        for i in 0..10 {
            *ptr.add(i) = (i * i) as i32;
            sum += *ptr.add(i);
        }
        println!("heap: 10 ints filled with i*i, sum = {}", sum);

        let bigger = Layout::array::<i32>(11).unwrap();
        let ptr = realloc(ptr as *mut u8, layout, bigger.size()) as *mut i32;
        *ptr.add(10) = 100;
        let sum: i32 = (0..11).map(|i| *ptr.add(i)).sum();
        println!("heap: grown to 11 ints, last = {}, sum = {}", *ptr.add(10), sum);

        let zptr = alloc_zeroed(layout) as *mut i32;
        let sum: i32 = (0..10).map(|i| *zptr.add(i)).sum();
        println!("heap: zeroed 10 ints, sum = {}", sum);

        let mut onstack = [0i32; 10];
        for (i, x) in onstack.iter_mut().enumerate() {
            *x = (i * 3) as i32;
        }
        println!("stack: 10 ints filled with i*3, sum = {}", onstack.iter().sum::<i32>());

        // deallocate with the layout each block now has
        dealloc(ptr as *mut u8, bigger);
        dealloc(zptr as *mut u8, layout);
    }
    println!("released");
}
