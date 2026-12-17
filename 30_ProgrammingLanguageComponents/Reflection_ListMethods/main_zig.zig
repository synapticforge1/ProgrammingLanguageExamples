// Rosetta Code: Reflection/List methods - https://rosettacode.org/wiki/Reflection/List_methods
// Transliterated from main_kt.kt (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Zig has no classes or inheritance and no run-time reflection (D73), but std.meta.declarations reflects a struct's declarations at
// compile time: the program lists the `pub fn` declarations of MyClass and of the MySuperClass it embeds, sorted by name.
// Declarations that are not `pub` (the internal, protected and private methods) are invisible to it.
const std = @import("std");

const MySuperClass = struct {
    pub fn mySuperClassMethod(self: MySuperClass) void {
        _ = self;
    }
};

const MyClass = struct {
    base: MySuperClass = .{},

    pub fn myPublicMethod(self: MyClass) void {
        _ = self;
    }
    fn myInternalMethod(self: MyClass) void {
        _ = self;
    }
    fn myProtectedMethod(self: MyClass) void {
        _ = self;
    }
    fn myPrivateMethod(self: MyClass) void {
        _ = self;
    }
};

fn countFns(comptime T: type) usize {
    var n: usize = 0;
    for (std.meta.declarations(T)) |name| {
        if (@typeInfo(@TypeOf(@field(T, name))) == .@"fn") n += 1;
    }
    return n;
}

fn collect(comptime T: type) [countFns(T)][]const u8 {
    var names: [countFns(T)][]const u8 = undefined;
    var i: usize = 0;
    for (std.meta.declarations(T)) |name| {
        if (@typeInfo(@TypeOf(@field(T, name))) == .@"fn") {
            names[i] = name;
            i += 1;
        }
    }
    return names;
}

fn lessThan(_: void, a: []const u8, b: []const u8) bool {
    return std.mem.lessThan(u8, a, b);
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const mine = comptime collect(MyClass);
    const sup = comptime collect(MySuperClass);
    var all: [mine.len + sup.len][]const u8 = undefined;
    for (mine, 0..) |n, i| all[i] = n;
    for (sup, 0..) |n, i| all[mine.len + i] = n;
    std.mem.sort([]const u8, &all, {}, lessThan);

    try w.print("List of methods declared in MyClass and its superclasses:\n\n", .{});
    for (all) |name| try w.print("{s}, public\n", .{name});
    try w.flush();
}
