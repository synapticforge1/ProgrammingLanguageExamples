// Rosetta Code: Table creation/Postal addresses - https://rosettacode.org/wiki/Table_creation/Postal_addresses
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in work_zig/ (D82); removal retries (Windows can briefly hold a deleted file).
const std = @import("std");

const record_length = 127; // 8 bytes id, 2 bytes text length, 117 bytes text
const file_name = "work_zig/addresses.dat";

const Address = struct {
    id: u64,
    name: []const u8,
    street: []const u8,
    city: []const u8,
    state: []const u8,
    zip_code: []const u8,
};

// Windows can briefly hold a deleted file, so removal retries.
fn removeWork(io: std.Io, cwd: std.Io.Dir) !void {
    var i: usize = 0;
    while (i < 50) : (i += 1) {
        cwd.deleteTree(io, "work_zig") catch {};
        cwd.access(io, "work_zig", .{}) catch return;
        io.sleep(.fromMilliseconds(20), .awake) catch {};
    }
    return error.CannotRemoveWork;
}

// copy s into dst padded with spaces
fn toFixedLength(dst: []u8, s: []const u8) void {
    @memset(dst, ' ');
    const n = @min(dst.len, s.len);
    @memcpy(dst[0..n], s[0..n]);
}

fn writeRecord(io: std.Io, cwd: std.Io.Dir, a: Address) !void {
    var rec = std.mem.zeroes([record_length]u8);
    std.mem.writeInt(u64, rec[0..8], a.id, .big);
    std.mem.writeInt(u16, rec[8..10], 117, .big);
    toFixedLength(rec[10..40], a.name);
    toFixedLength(rec[40..90], a.street);
    toFixedLength(rec[90..115], a.city);
    toFixedLength(rec[115..117], a.state);
    toFixedLength(rec[117..127], a.zip_code);
    const f = try cwd.openFile(io, file_name, .{ .mode = .read_write });
    defer f.close(io);
    try f.writePositionalAll(io, &rec, (a.id - 1) * record_length);
}

fn trimEnd(s: []const u8) []const u8 {
    return std.mem.trimEnd(u8, s, " ");
}

fn readRecord(io: std.Io, cwd: std.Io.Dir, w: *std.Io.Writer, id: u64) !void {
    var rec: [record_length]u8 = undefined;
    const f = try cwd.openFile(io, file_name, .{});
    defer f.close(io);
    _ = try f.readPositionalAll(io, &rec, (id - 1) * record_length);
    if (std.mem.readInt(u64, rec[0..8], .big) != id) {
        try w.print("Database is corrupt\n", .{});
        try w.flush();
        std.process.exit(1);
    }
    const n = std.mem.readInt(u16, rec[8..10], .big);
    const text = rec[10 .. 10 + n];
    try w.print("Id       : {d}\nName     : {s}\nStreet   : {s}\nCity     : {s}\nState    : {s}\nZip Code : {s}\n\n", .{
        id,
        trimEnd(text[0..30]),
        trimEnd(text[30..80]),
        trimEnd(text[80..105]),
        text[105..107],
        trimEnd(text[107..]),
    });
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), io, &buf);
    const w = &fw.interface;
    const cwd = std.Io.Dir.cwd();

    try removeWork(io, cwd);
    try cwd.createDir(io, "work_zig", .default_dir);
    try cwd.writeFile(io, .{ .sub_path = file_name, .data = "" });

    const addresses = [_]Address{
        .{ .id = 1, .name = "FSF Inc.", .street = "51 Franklin Street", .city = "Boston", .state = "MA", .zip_code = "02110-1301" },
        .{ .id = 2, .name = "The White House", .street = "The Oval Office, 1600 Pennsylvania Avenue NW", .city = "Washington", .state = "DC", .zip_code = "20500" },
    };
    // write the address records to the file
    for (addresses) |a| try writeRecord(io, cwd, a);

    // now read them back in reverse order and print them out
    var i: u64 = 2;
    while (i >= 1) : (i -= 1) try readRecord(io, cwd, w, i);
    try w.flush();
    try removeWork(io, cwd);
}
