// Rosetta Code: Classes - https://rosettacode.org/wiki/Classes
// Transliterated from main_rs.rs (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Zig has no classes: a struct with a constructor function and methods plays the part.
const std = @import("std");

const MyClass = struct {
    variable: i32, // instance variable

    fn init() MyClass { // constructor
        return .{ .variable = 0 };
    }

    fn someMethod(self: *MyClass) void {
        self.variable = 1;
    }
};

const MyOtherClass = struct {
    var count: u32 = 0; // Population of MyOtherClass objects (a container-level variable)

    name: []const u8,
    gender: []const u8,
    age: []const u8,

    fn init(name: []const u8, gender: ?[]const u8, age: ?[]const u8) MyOtherClass {
        count += 1;
        return .{ .name = name, .gender = gender orelse "Male", .age = age orelse "-" };
    }
};

pub fn main(init: std.process.Init) !void {
    var buf: [1024]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    var instance = MyClass.init();
    instance.someMethod();

    const person1 = MyOtherClass.init("John", null, null);
    try w.print("Name: {s}\tGender: {s}\tAge: {s}\n", .{ person1.name, person1.gender, person1.age });
    try w.print("\n", .{});

    const person2 = MyOtherClass.init("Jane", "Female", "23");
    try w.print("Name: {s}\tGender: {s}\tAge: {s}\n", .{ person2.name, person2.gender, person2.age });
    try w.flush();
}
