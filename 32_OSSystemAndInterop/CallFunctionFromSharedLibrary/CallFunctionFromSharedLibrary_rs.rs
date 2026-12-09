use std::os::raw::{c_int, c_void};
use std::ffi::CString;
use libloading::{Library, Symbol};

fn main() {
    let lib = Library::new("add.so").expect("Failed to load library");
    unsafe {
        let add: Symbol<unsafe extern "C" fn(c_int, c_int) -> c_int> =
            lib.get(b"add\0").expect("Failed to load function");
        println!("{}", add(1, 2));
    }
}


