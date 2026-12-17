// Rosetta Code: Pragmatic directives - https://rosettacode.org/wiki/Pragmatic_directives
// Written for this collection from the task description (Rosetta Code has no Rust solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#![allow(dead_code, unused_variables)]

use std::mem::size_of;

#[repr(C)]
struct Padded {
    c: u8,
    i: u32,
}

#[repr(C, packed)]
struct Packed {
    c: u8,
    i: u32,
}

#[inline(never)]
fn add(a: i32, b: i32) -> i32 {
    a + b
}

#[deprecated(note = "use add")]
fn old_add(a: i32, b: i32) -> i32 {
    a + b
}

#[cfg(target_pointer_width = "64")]
fn width() -> &'static str {
    "64-bit"
}

#[cfg(not(target_pointer_width = "64"))]
fn width() -> &'static str {
    "not 64-bit"
}

#[must_use]
fn twice(x: i32) -> i32 {
    2 * x
}

fn main() {
    let unused = 1; // #![allow(unused_variables)] at the top of the file silences the warning
    println!("#![allow(dead_code, unused_variables)] applied to the whole file");
    println!("size_of Padded (#[repr(C)])         = {}", size_of::<Padded>());
    println!("size_of Packed (#[repr(C, packed)]) = {}", size_of::<Packed>());
    println!("#[inline(never)] add(2, 3) = {}", add(2, 3));
    #[allow(deprecated)]
    let r = old_add(2, 3);
    println!("#[deprecated] old_add(2, 3) = {} (warning silenced by #[allow(deprecated)])", r);
    println!("#[cfg(target_pointer_width = \"64\")] chose: {}", width());
    println!("#[must_use] twice(21) = {}", twice(21));
}
