// Rosetta Code: Bifid cipher - https://rosettacode.org/wiki/Bifid_cipher
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 (stdout writer, fixed buffers instead of the removed managed ArrayList). See ATTRIBUTION.md.
const std = @import("std");

const Point = struct {
    row: usize,
    col: usize,
};

const Bifid = struct {
    grid: [6][6]u8,
    coordinates: [256]?Point,
    n: usize,

    pub fn init(n: usize, text: []const u8) !Bifid {
        if (text.len != n * n) {
            return error.IncorrectLength;
        }

        var self = Bifid{
            .grid = undefined,
            .coordinates = @as([256]?Point, @splat(null)),
            .n = n,
        };

        var row: usize = 0;
        var col: usize = 0;

        for (text) |ch| {
            self.grid[row][col] = ch;
            self.coordinates[ch] = .{ .row = row, .col = col };

            col += 1;
            if (col == n) {
                col = 0;
                row += 1;
            }
        }

        if (n == 5) {
            // Handle I/J as the same letter in traditional 5x5 grid
            self.coordinates['J'] = self.coordinates['I'];
        }

        return self;
    }

    // Letters that are not in the square (spaces) are ignored. The result goes into out.
    pub fn encrypt(self: *const Bifid, text: []const u8, out: []u8) []u8 {
        var row_one: [128]usize = undefined;
        var row_two: [64]usize = undefined;
        var count: usize = 0;

        for (text) |ch| {
            if (self.coordinates[ch]) |coordinate| {
                row_one[count] = coordinate.row;
                row_two[count] = coordinate.col;
                count += 1;
            }
        }

        // Extend row_one with all elements from row_two
        for (row_two[0..count], 0..) |col, k| {
            row_one[count + k] = col;
        }

        var len: usize = 0;
        var i: usize = 0;
        while (i + 1 < count * 2) : (i += 2) {
            out[len] = self.grid[row_one[i]][row_one[i + 1]];
            len += 1;
        }
        return out[0..len];
    }

    pub fn decrypt(self: *const Bifid, text: []const u8, out: []u8) []u8 {
        var row: [128]usize = undefined;
        var count: usize = 0;

        for (text) |ch| {
            if (self.coordinates[ch]) |coordinate| {
                row[count] = coordinate.row;
                row[count + 1] = coordinate.col;
                count += 2;
            }
        }

        const middle = count / 2;
        for (0..middle) |i| {
            out[i] = self.grid[row[i]][row[i + middle]];
        }
        return out[0..middle];
    }

    // Prints the square the way Python's pprint prints a tuple of tuples.
    pub fn display(self: *const Bifid, w: *std.Io.Writer) !void {
        for (0..self.n) |r| {
            try w.writeAll(if (r == 0) "((" else " (");
            for (0..self.n) |c| {
                if (c > 0) try w.writeAll(", ");
                try w.print("'{c}'", .{self.grid[r][c]});
            }
            try w.writeAll(if (r == self.n - 1) "))\n" else "),\n");
        }
    }
};

fn runTest(bifid: *const Bifid, message: []const u8, w: *std.Io.Writer) !void {
    try bifid.display(w);
    try w.print("Message  : {s}\n", .{message});

    var buf1: [128]u8 = undefined;
    const encrypted = bifid.encrypt(message, &buf1);
    try w.print("Encrypted: {s}\n", .{encrypted});

    var buf2: [128]u8 = undefined;
    const decrypted = bifid.decrypt(encrypted, &buf2);
    try w.print("Decrypted: {s}\n\n", .{decrypted});
}

pub fn main(init: std.process.Init) !void {
    var buf: [8192]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const typical = try Bifid.init(5, "ABCDEFGHIKLMNOPQRSTUVWXYZ");
    const example = try Bifid.init(5, "BGWKZQPNDSIOAXEFCLUMTHYVR");
    const playfire = try Bifid.init(5, "PLAYFIREXMBCDGHKNOQSTUVWZ");
    const alnum = try Bifid.init(6, "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789");

    // "The invasion will start on the first of January" in upper case, and with J replaced by I
    const upper = "THE INVASION WILL START ON THE FIRST OF JANUARY";
    var no_j: [upper.len]u8 = undefined;
    for (upper, 0..) |ch, i| no_j[i] = if (ch == 'J') 'I' else ch;

    try runTest(&typical, "ATTACKATDAWN", w);
    try runTest(&example, "FLEEATONCE", w);
    try runTest(&typical, "FLEEATONCE", w);
    try runTest(&playfire, &no_j, w);
    try runTest(&alnum, upper, w);
    try w.flush();
}
