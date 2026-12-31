// Original example from this collection (not a Rosetta Code task): AccuracyTests/no_round
// Transliterated from main_py.py, with the language's own division and default printing. ../RESULTS.md compares the languages.
const std = @import("std");

fn show(w: *std.Io.Writer, first: u32, last: u32) !void {
    // Note (Zig 0.17): numbers known when compiling are worked out with more digits than f64 has, so 0.1 + 0.2 prints
    // 0.3. The division here uses f64 variables.
    var n = first;
    while (n <= last) : (n += 1) {
        const x: f64 = @floatFromInt(n);
        try w.print("{}\n", .{x / 9.0});
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try show(w, 1, 18);
    try show(w, 56998, 57006);
    try w.flush();
}
