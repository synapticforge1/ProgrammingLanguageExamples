// Rosetta Code: Terminal control/Dimensions - https://rosettacode.org/wiki/Terminal_control/Dimensions
// Transliterated from main_c.c (Rosetta Code has no Rust solution; the old main_rs.rs held an unrelated template). Task text: GFDL 1.3. See ATTRIBUTION.md.
use std::os::windows::io::AsRawHandle;

#[repr(C)]
#[derive(Default)]
struct Coord {
    x: i16,
    y: i16,
}
#[repr(C)]
#[derive(Default)]
struct SmallRect {
    left: i16,
    top: i16,
    right: i16,
    bottom: i16,
}
#[repr(C)]
#[derive(Default)]
struct ConsoleScreenBufferInfo {
    size: Coord,
    cursor_position: Coord,
    attributes: u16,
    window: SmallRect,
    maximum_window_size: Coord,
}

#[link(name = "kernel32")]
unsafe extern "system" {
    fn GetConsoleScreenBufferInfo(h: *mut std::ffi::c_void, info: *mut ConsoleScreenBufferInfo) -> i32;
}

fn main() {
    let (mut columns, mut rows) = (80i32, 25i32); // fallback when stdout is not a console (D65)
    let mut info = ConsoleScreenBufferInfo::default();
    let h = std::io::stdout().as_raw_handle();
    if unsafe { GetConsoleScreenBufferInfo(h, &mut info) } != 0 {
        columns = info.window.right as i32 - info.window.left as i32 + 1;
        rows = info.window.bottom as i32 - info.window.top as i32 + 1;
    }
    println!("({}, {})", columns, rows);
}
