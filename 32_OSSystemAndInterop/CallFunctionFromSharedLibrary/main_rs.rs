---
[dependencies]
libloading = "0.8"
---
// Rosetta Code: Call a function in a shared library - https://rosettacode.org/wiki/Call_a_function_in_a_shared_library
// Adapted from the Rosetta Code Rust solution (GFDL 1.3), updated to use the libloading crate (dlopen/LoadLibrary) and the library built by verify (D45). See ATTRIBUTION.md.
use std::env;
use std::ffi::{c_char, c_int, CString};
use std::path::PathBuf;

use libloading::{Library, Symbol};

static mut HANDLE: c_int = -1;

fn builtin_openimage(path: &str) -> c_int {
    eprintln!("internal openimage opens {}", path);
    unsafe {
        HANDLE += 1;
        HANDLE
    }
}

fn main() {
    let dir = env::var("EXAMPLE_BUILD_DIR").unwrap_or_else(|_| ".".to_string());
    let name = if cfg!(windows) { "fakeimglib.dll" } else { "libfakeimglib.so" };
    let path = PathBuf::from(dir).join(name);
    let image = "path/to/image";

    let handle = unsafe {
        match Library::new(&path) {
            Ok(lib) => match lib.get::<unsafe extern "C" fn(*const c_char) -> c_int>(b"openimage\0") {
                Ok(openimage) => {
                    let openimage: Symbol<unsafe extern "C" fn(*const c_char) -> c_int> = openimage;
                    let c_path = CString::new(image).unwrap();
                    openimage(c_path.as_ptr())
                }
                Err(_) => builtin_openimage(image),
            },
            Err(_) => builtin_openimage(image),
        }
    };
    println!("opened with handle {}", handle);
}
