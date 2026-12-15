// Rosetta Code: Machine code - https://rosettacode.org/wiki/Machine_code
// Adapted from the Rosetta Code Rust solution (GFDL 1.3), updated for x64 Windows (D40): VirtualAlloc instead of libc mprotect. See ATTRIBUTION.md.
// Replaces the delta_bearing placeholder that stood in main_rs.rs (D17).
use std::ffi::c_void;
use std::ptr;

#[link(name = "kernel32")]
unsafe extern "system" {
    fn VirtualAlloc(addr: *mut c_void, size: usize, alloc_type: u32, protect: u32) -> *mut c_void;
    fn VirtualFree(addr: *mut c_void, size: usize, free_type: u32) -> i32;
}

fn main() {
    // mov eax, ecx ; add eax, edx ; ret   (Windows x64: arguments in ECX, EDX)
    let bytes: [u8; 5] = [0x89, 0xc8, 0x01, 0xd0, 0xc3];
    unsafe {
        // MEM_COMMIT|MEM_RESERVE, PAGE_EXECUTE_READWRITE
        let page = VirtualAlloc(ptr::null_mut(), bytes.len(), 0x1000 | 0x2000, 0x40);
        assert!(!page.is_null(), "VirtualAlloc failed");
        ptr::copy_nonoverlapping(bytes.as_ptr(), page as *mut u8, bytes.len());
        let f: extern "C" fn(i32, i32) -> i32 = std::mem::transmute(page);
        let return_value = f(7, 12);
        VirtualFree(page, 0, 0x8000); // MEM_RELEASE
        assert_eq!(return_value, 19);
        println!("{}", return_value);
    }
}
