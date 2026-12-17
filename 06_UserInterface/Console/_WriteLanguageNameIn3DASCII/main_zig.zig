// Rosetta Code: Write language name in 3D ASCII - https://rosettacode.org/wiki/Write_language_name_in_3D_ASCII
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const art =
    \\ ____                                      __         __
    \\/\  _`\                                   /\ \__     /\ \__
    \\\ \ \L\ \      ___      ____     __       \ \ ,_\    \ \ ,_\      __
    \\ \ \ ,  /     / __`\   /',__\   /'__`\     \ \ \/     \ \ \/    /'__`\
    \\  \ \ \\ \   /\ \L\ \ /\__, `\ /\  __/      \ \ \_     \ \ \_  /\ \L\.\_
    \\   \ \_\ \_\ \ \____/ \/\____/ \ \____\      \ \__\     \ \__\ \ \__/.\_\
    \\    \/_/\/ /  \/___/   \/___/   \/____/       \/__/      \/__/  \/__/\/_/
;

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try w.print("{s}\n", .{art});
    try w.flush();
}
