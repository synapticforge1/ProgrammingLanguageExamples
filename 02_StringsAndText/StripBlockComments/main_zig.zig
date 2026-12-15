// Rosetta Code: Strip block comments - https://rosettacode.org/wiki/Strip_block_comments
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const sample1 =
    \\  /**
    \\   * Some comments
    \\   * longer comments here that we can parse.
    \\   *
    \\   * Rahoo 
    \\   */
    \\   function subroutine() {
    \\    a = /* inline comment */ b + c ;
    \\   }
    \\   /*/ <-- tricky comments */
    \\
    \\   /**
    \\    * Another comment.
    \\    */
    \\    function something() {
    \\    }
;

const sample2 =
    \\  /**
    \\   * Some comments
    \\   * longer comments here that we can parse.
    \\   *
    \\   * Rahoo 
    \\   *//*
    \\   function subroutine() {
    \\    a = /* inline comment */ b + c ;
    \\   }
    \\   /*/ <-- tricky comments */
    \\   */
    \\   /**
    \\    * Another comment.
    \\    */
    \\    function something() {
    \\    }
;

// Strips first nest of block comments
fn commentstripper1(a: std.mem.Allocator, txt0: []const u8, deliml: []const u8, delimr: []const u8) ![]const u8 {
    if (std.mem.indexOf(u8, txt0, deliml)) |indx| {
        const rest = try commentstripper1(a, txt0[indx + deliml.len ..], deliml, delimr);
        const indx2 = std.mem.indexOf(u8, rest, delimr) orelse @panic("Cannot find closing comment delimiter");
        return std.mem.concat(a, u8, &.{ txt0[0..indx], rest[indx2 + delimr.len ..] });
    }
    return txt0;
}

// Strips nests of block comments
fn commentstripper(a: std.mem.Allocator, txt0: []const u8, deliml: []const u8, delimr: []const u8) ![]const u8 {
    var txt = txt0;
    while (std.mem.indexOf(u8, txt, deliml) != null) {
        txt = try commentstripper1(a, txt, deliml, delimr);
    }
    return txt;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const a = init.arena.allocator();

    try w.writeAll("\nNON-NESTED BLOCK COMMENT EXAMPLE:\n");
    try w.print("{s}\n", .{try commentstripper(a, sample1, "/*", "*/")});
    try w.writeAll("\nNESTED BLOCK COMMENT EXAMPLE:\n");
    try w.print("{s}\n", .{try commentstripper(a, sample2, "/*", "*/")});
    try w.flush();
}
