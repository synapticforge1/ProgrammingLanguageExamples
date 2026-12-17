// Rosetta Code: Scope modifiers - https://rosettacode.org/wiki/Scope_modifiers
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Zig has no closures and forbids a local that shadows another name, so locals get distinct names and the outer value is passed in. Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const x = "From global scope"; // container-level constant, visible to every function in the file

var w: *std.Io.Writer = undefined;

fn scopedLocal() !void {
    const local_x = "scope local"; // Zig rejects `const x` here: a local may not shadow a declaration
    try w.print("scoped_local scope gives x = {s}\n", .{local_x});
}
fn scopedNonlocal(outer_x: []const u8) !void { // no closures: the enclosing value is a parameter
    try w.print("scoped_nonlocal scope gives x = {s}\n", .{outer_x});
}
fn scopedGlobal() !void {
    try w.print("scoped_global scope gives x = {s}\n", .{x});
}
fn scopedNotdefinedlocally(outer_x: []const u8) !void {
    try w.print("scoped_notdefinedlocally scope gives x = {s}\n", .{outer_x});
}

fn outerfunc() !void {
    const outer_x = "From scope at outerfunc";
    try scopedLocal();
    try scopedNonlocal(outer_x);
    try scopedGlobal();
    try scopedNotdefinedlocally(outer_x);
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    w = &fw.interface;
    try outerfunc();
    try w.flush();
}
