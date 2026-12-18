// Rosetta Code: Object serialization - https://rosettacode.org/wiki/Object_serialization
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Zig has no classes or serialization library: Person embeds Entity, print goes through a function pointer, and the objects are written by hand (tag byte, 32-bit length, name) to work_zig/objects.dat (D82); removal retries (Windows can briefly hold a deleted file).
const std = @import("std");

const Entity = struct {
    tag: u8,
    name: []const u8,
    printFn: *const fn (*const Entity, *std.Io.Writer) anyerror!void,

    fn printName(e: *const Entity, w: *std.Io.Writer) anyerror!void {
        try w.print("{s}\n", .{e.name});
    }

    fn initEntity() Entity {
        return .{ .tag = 0, .name = "Entity", .printFn = printName };
    }

    // Person inherits from Entity and overrides the constructor
    fn initPerson() Entity {
        var e = initEntity();
        e.tag = 1;
        e.name = "Cletus";
        return e;
    }

    fn print(e: *const Entity, w: *std.Io.Writer) anyerror!void {
        try e.printFn(e, w);
    }

    fn write(e: *const Entity, out: *std.Io.Writer) !void {
        try out.writeByte(e.tag);
        try out.writeInt(u32, @intCast(e.name.len), .little);
        try out.writeAll(e.name);
    }
};

// Windows can briefly hold a deleted file, so removal retries.
fn removeWork(io: std.Io, cwd: std.Io.Dir) void {
    var i: usize = 0;
    while (i < 50) : (i += 1) {
        cwd.deleteTree(io, "work_zig") catch {};
        cwd.access(io, "work_zig", .{}) catch return;
        io.sleep(.fromMilliseconds(20), .awake) catch {};
    }
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), io, &buf);
    const w = &fw.interface;
    const cwd = std.Io.Dir.cwd();

    const instance1 = Entity.initPerson();
    try instance1.print(w);
    const instance2 = Entity.initEntity();
    try instance2.print(w);

    removeWork(io, cwd);
    cwd.createDir(io, "work_zig", .default_dir) catch {};

    // Serialize
    var data: [256]u8 = undefined;
    var dw: std.Io.Writer = .fixed(&data);
    try instance1.write(&dw);
    try instance2.write(&dw);
    try cwd.writeFile(io, .{ .sub_path = "work_zig/objects.dat", .data = dw.buffered() });
    try w.print("Serialized...\n", .{});

    // Unserialize: the tag byte decides the class
    var rbuf: [256]u8 = undefined;
    const read = try cwd.readFile(io, "work_zig/objects.dat", &rbuf);
    var loaded: [2]Entity = undefined;
    var count: usize = 0;
    var pos: usize = 0;
    while (pos < read.len and count < loaded.len) {
        var e = if (read[pos] == 1) Entity.initPerson() else Entity.initEntity();
        const n = std.mem.readInt(u32, read[pos + 1 ..][0..4], .little);
        e.name = read[pos + 5 ..][0..n];
        pos += 5 + n;
        loaded[count] = e;
        count += 1;
    }
    try w.print("Unserialized...\n", .{});

    for (loaded[0..count]) |*e| try e.print(w);
    try w.flush();
    removeWork(io, cwd);
}
