// Rosetta Code: Reflection/List properties - https://rosettacode.org/wiki/Reflection/List_properties
// Transliterated from main_ts.ts (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Zig has no classes or inheritance: Base is embedded in Example. The fields come from @typeInfo at compile time
// (declaration order, which is fixed); prop3 and prop4 are the struct's public functions named prop*.
// Changed (D102): the list is sorted by name, as in the other languages.
const std = @import("std");

const Base = struct {
    baseProp: []const u8,
    protectedProp: []const u8 = "inherited protected value",
};

const Example = struct {
    base: Base,
    prop1: []const u8,
    prop2: i32,
    privateProp: []const u8 = "private value",

    pub fn prop3(_: *const Example) []const u8 {
        return "property without backing field";
    }
    pub fn prop4(_: *const Example) []const u8 {
        return "delegated value";
    }
};

const Lines = std.ArrayList([]const u8);

fn add(a: std.mem.Allocator, lines: *Lines, name: []const u8, value: anytype) !void {
    const T = @TypeOf(value);
    if (T == []const u8) {
        try lines.append(a, try std.fmt.allocPrint(a, "{s: <13} -> {s}", .{ name, value }));
    } else {
        try lines.append(a, try std.fmt.allocPrint(a, "{s: <13} -> {d}", .{ name, value }));
    }
}

fn lessThan(_: void, x: []const u8, y: []const u8) bool {
    return std.mem.lessThan(u8, x, y);
}

fn listFields(a: std.mem.Allocator, lines: *Lines, comptime T: type, obj: T) !void {
    const info = @typeInfo(T).@"struct";
    inline for (info.field_names, info.field_types) |name, ft| {
        if (ft == Base) {
            try listFields(a, lines, Base, @field(obj, name));
        } else {
            try add(a, lines, name, @field(obj, name));
        }
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const example = Example{
        .base = .{ .baseProp = "inherited public value" },
        .prop1 = "abc",
        .prop2 = 1,
    };
    const a = init.arena.allocator();
    var lines: Lines = .empty;
    try listFields(a, &lines, Example, example);
    inline for (@typeInfo(Example).@"struct".decl_names) |name| {
        try add(a, &lines, name, @field(Example, name)(&example));
    }
    std.mem.sort([]const u8, lines.items, {}, lessThan);
    for (lines.items) |line| try w.print("{s}\n", .{line});
    try w.flush();
}
