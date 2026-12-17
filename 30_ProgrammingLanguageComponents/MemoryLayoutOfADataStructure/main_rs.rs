// Rosetta Code: Memory layout of a data structure - https://rosettacode.org/wiki/Memory_layout_of_a_data_structure
// Transliterated from main_go.go (Rosetta Code has no Rust solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
use std::mem::size_of;

// One bit per pin in a u16, like the Go version; repr(transparent) keeps the layout of the u16.
#[repr(transparent)]
#[derive(Clone, Copy)]
struct Rs232P9(u16);

impl Rs232P9 {
    const CD: u16 = 1 << 0;
    const RD: u16 = 1 << 1;
    const TD: u16 = 1 << 2;
    const DTR: u16 = 1 << 3;
    const SG: u16 = 1 << 4;
    const DSR: u16 = 1 << 5;
    const RTS: u16 = 1 << 6;
    const CTS: u16 = 1 << 7;
    const RI: u16 = 1 << 8;
}

// The same nine pins as nine bool fields, laid out like C: one byte each.
#[repr(C)]
#[allow(dead_code)]
struct Rs232Bools { cd: bool, rd: bool, td: bool, dtr: bool, sg: bool, dsr: bool, rts: bool, cts: bool, ri: bool }

fn main() {
    let p = Rs232P9(Rs232P9::RI | Rs232P9::TD | Rs232P9::CD);
    println!("RS-232 9-pin plug as a Rust repr(transparent) u16 flag word");
    println!("size: {} bytes", size_of::<Rs232P9>());
    println!("size as nine bool fields (repr(C)): {} bytes", size_of::<Rs232Bools>());
    println!("word: 0x{:04x}", p.0);
    let names = ["CD", "RD", "TD", "DTR", "SG", "DSR", "RTS", "CTS", "RI"];
    let line: Vec<String> = names.iter().enumerate().map(|(i, n)| format!("{}={}", n, (p.0 >> i) & 1)).collect();
    println!("{}", line.join(" "));
}
