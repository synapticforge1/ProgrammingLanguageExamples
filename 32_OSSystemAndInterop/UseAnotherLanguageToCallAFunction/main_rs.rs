// Rosetta Code: Use another language to call a function - https://rosettacode.org/wiki/Use_another_language_to_call_a_function
// Adapted from the Rosetta Code Rust solution (GFDL 1.3), updated to run as the Query process (no libc crate). See ATTRIBUTION.md.
// Changed (D37): the file was the delta_bearing placeholder (D17); it is now the Query process of the host-based task.
// D37: host.c (the task's C main) calls Query by starting this program: it reads the buffer capacity as a decimal line on stdin and prints the string and a newline if it fits, nothing if not.
use std::io::{self, BufRead};

/// Query as the task declares it (extern "C"), working on a raw buffer.
#[allow(non_snake_case)]
pub unsafe extern "C" fn Query(data: *mut u8, length: *mut usize) -> i32 {
    let string = b"Here am I";
    if *length < string.len() {
        0
    } else {
        std::ptr::copy_nonoverlapping(string.as_ptr(), data, string.len());
        *length = string.len();
        1
    }
}

fn main() {
    let mut line = String::new();
    if io::stdin().lock().read_line(&mut line).unwrap_or(0) == 0 {
        return;
    }
    let Ok(mut size) = line.trim().parse::<usize>() else { return };
    let mut buffer = vec![0u8; size.max(16)];
    if unsafe { Query(buffer.as_mut_ptr(), &mut size) } != 0 {
        println!("{}", String::from_utf8_lossy(&buffer[..size]));
    }
}
