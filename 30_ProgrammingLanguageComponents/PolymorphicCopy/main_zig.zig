// Rosetta Code: Polymorphic copy - https://rosettacode.org/wiki/Polymorphic_copy
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Zig has no classes: T, S1 and S2 are one struct whose first field points to a table of functions (a vtable), and
// clone copies the whole struct, so the copy keeps the same table and so the same class.
const std = @import("std");

const Obj = struct {
    vt: *const VTable,
    myValue: []const u8,

    const VTable = struct {
        name: []const u8,
        word: []const u8,
    };

    fn speak(self: *const Obj, w: *std.Io.Writer) !void {
        try w.print("{s} {s} {s}\n", .{ self.vt.name, self.vt.word, self.myValue });
    }

    fn clone(self: *const Obj, alloc: std.mem.Allocator) !*Obj {
        const c = try alloc.create(Obj);
        c.* = self.*;
        return c;
    }
};

const t_vt = Obj.VTable{ .name = "T", .word = "Hello" };
const s1_vt = Obj.VTable{ .name = "S1", .word = "Meow" };
const s2_vt = Obj.VTable{ .name = "S2", .word = "Woof" };

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const alloc = init.arena.allocator();

    try w.print("creating initial objects of types S1, S2, and T\n", .{});
    const a = try alloc.create(Obj);
    a.* = .{ .vt = &s1_vt, .myValue = "I'm a T." };
    a.myValue = "Green";
    try a.speak(w);

    const b = try alloc.create(Obj);
    b.* = .{ .vt = &s2_vt, .myValue = "I'm a T." };
    b.myValue = "Blue";
    try b.speak(w);

    var u = try alloc.create(Obj);
    u.* = .{ .vt = &t_vt, .myValue = "I'm a T." };
    u.myValue = "Purple";
    try u.speak(w);

    try w.print("Making copy of a as u, colors and types should match\n", .{});
    u = try a.clone(alloc);
    try u.speak(w);
    try a.speak(w);
    try w.print("Assigning new color to u, A's color should be unchanged.\n", .{});
    u.myValue = "Orange";
    try u.speak(w);
    try a.speak(w);

    try w.print("Assigning u to reference same object as b, colors and types should match\n", .{});
    u = b;
    try u.speak(w);
    try b.speak(w);
    try w.print("Assigning new color to u. Since u,b references same object b's color changes as well\n", .{});
    u.myValue = "Yellow";
    try u.speak(w);
    try b.speak(w);
    try w.flush();
}
