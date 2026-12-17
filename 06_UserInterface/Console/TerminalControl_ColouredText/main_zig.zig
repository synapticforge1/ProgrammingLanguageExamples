// Rosetta Code: Terminal control/Coloured text - https://rosettacode.org/wiki/Terminal_control/Coloured_text
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// D65: raw ANSI codes. NO_COLOR (which verify sets) is ignored on purpose: the task is to write colour codes.
const std = @import("std");

const esc = "\x1b[";
const reset = esc ++ "0m";
const pad: [40]u8 = @splat(' ');

fn line(w: *std.Io.Writer, codes: []const u8, text: []const u8) !void {
    try w.print("{s}{s}{s}\n", .{ codes, text, reset });
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try line(w, esc ++ "31m", "FATAL ERROR! Cannot write to /boot/vmlinuz-3.2.0-33-generic");
    try line(w, esc ++ "44m" ++ esc ++ "33m", "What a cute console!");
    try line(w, "", "This is an " ++ esc ++ "1m" ++ "important" ++ esc ++ "22m" ++ " word");
    try line(w, esc ++ "33m", "Rosetta Code!");
    try line(w, esc ++ "36m", "Rosetta Code!");
    try line(w, esc ++ "32m", "Rosetta Code!");
    try line(w, esc ++ "35m", "Rosetta Code!");
    try line(w, esc ++ "43m" ++ esc ++ "34m" ++ esc ++ "1m", &pad ++ " == Good Bye!");
    try w.flush();
}
