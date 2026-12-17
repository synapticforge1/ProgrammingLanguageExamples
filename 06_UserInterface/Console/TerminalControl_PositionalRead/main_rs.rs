// Rosetta Code: Terminal control/Positional read - https://rosettacode.org/wiki/Terminal_control/Positional_read
// Transliterated from main_c.c (Rosetta Code has no Rust solution; the old main_rs.rs held an unrelated template). Task text: GFDL 1.3. See ATTRIBUTION.md.
use std::io::Write;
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
    fn ReadConsoleOutputCharacterW(h: *mut std::ffi::c_void, buf: *mut u16, len: u32, pos: Coord, read: *mut u32) -> i32;
}

fn main() {
    let grid = [
        "T@4;4G,XIJ", ">C+PE0)RM;", "JEV6B/8E?H", "FSC>41UIGR", "V>41JMXMOW",
        "IY0*KH6M;B", "-6<UL*>DU7", "MZ))<5D:B8", ".@UB/P6UQ)", "<9HYH)<ZJF",
    ];
    for line in grid {
        println!("{}", line);
    }
    std::io::stdout().flush().unwrap();

    let mut c = grid[5].as_bytes()[2] as char; // the program's own copy (D65 fallback)

    // On a real console, read the character back from the screen instead.
    let mut info = ConsoleScreenBufferInfo::default();
    let h = std::io::stdout().as_raw_handle();
    if unsafe { GetConsoleScreenBufferInfo(h, &mut info) } != 0 {
        let pos = Coord { x: 2, y: info.cursor_position.y - 10 + 5 }; // column 3, row 6 of the grid
        let mut ch = [0u16; 1];
        let mut len = 0u32;
        if unsafe { ReadConsoleOutputCharacterW(h, ch.as_mut_ptr(), 1, pos, &mut len) } != 0 && len > 0 {
            c = char::from_u32(ch[0] as u32).unwrap_or(c);
        }
    }
    println!("Character at column 3, row 6 = {}", c);
}
