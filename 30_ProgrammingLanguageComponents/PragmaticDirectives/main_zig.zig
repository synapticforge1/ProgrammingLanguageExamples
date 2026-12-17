// Rosetta Code: Pragmatic directives - https://rosettacode.org/wiki/Pragmatic_directives
// Transliterated from main_rs.rs (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Zig has no preprocessor or pragma lines; its directives are builtin functions that take effect in the scope
// where they are called, and container modifiers such as packed and extern.
const std = @import("std");

const Padded = extern struct { c: u8, i: u32 };
const Packed = packed struct { c: u8, i: u32 };

// @setEvalBranchQuota raises the compile-time branch limit for this function only (the default is 1000).
fn sumTo(comptime n: u32) u32 {
    @setEvalBranchQuota(10000);
    var s: u32 = 0;
    var i: u32 = 0;
    while (i <= n) : (i += 1) s += i;
    return s;
}

noinline fn add(a: i32, b: i32) i32 {
    return a + b;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    try w.print("@sizeOf extern struct = {d}\n", .{@sizeOf(Padded)});
    try w.print("@bitSizeOf packed struct = {d}\n", .{@bitSizeOf(Packed)});
    try w.print("@setEvalBranchQuota(10000) comptime sumTo(2000) = {d}\n", .{comptime sumTo(2000)});
    try w.print("noinline add(2, 3) = {d}\n", .{add(2, 3)});
    {
        // @setRuntimeSafety changes overflow checking for this block only; wrapping add (+%) is defined either way.
        @setRuntimeSafety(false);
        var x: u8 = 255;
        x +%= 1;
        try w.print("@setRuntimeSafety(false) block: 255 +% 1 = {d}\n", .{x});
    }
    try w.flush();
}
