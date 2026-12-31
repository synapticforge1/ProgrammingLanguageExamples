// Rosetta Code: Matrix-exponentiation operator - https://rosettacode.org/wiki/Matrix-exponentiation_operator
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 (std.Io writer, std.process.Init arena allocator, ArrayList.empty) and the shared test data. See ATTRIBUTION.md.
const std = @import("std");
const ArrayList = std.ArrayList;
const Allocator = std.mem.Allocator;

const SqMat = struct {
    data: ArrayList(ArrayList(i64)),
    allocator: Allocator,

    const Self = @This();

    pub fn init(allocator: Allocator, mat_size: usize) !Self {
        var mat = Self{
            .data = ArrayList(ArrayList(i64)).empty,
            .allocator = allocator,
        };

        for (0..mat_size) |_| {
            var row = ArrayList(i64).empty;
            for (0..mat_size) |_| {
                try row.append(allocator, 0);
            }
            try mat.data.append(allocator, row);
        }

        return mat;
    }

    pub fn initWithData(allocator: Allocator, data: []const []const i64) !Self {
        var mat = Self{
            .data = ArrayList(ArrayList(i64)).empty,
            .allocator = allocator,
        };

        for (data) |row_data| {
            var row = ArrayList(i64).empty;
            for (row_data) |val| {
                try row.append(allocator, val);
            }
            try mat.data.append(allocator, row);
        }

        return mat;
    }

    pub fn clone(self: *const Self) !Self {
        var new_mat = Self{
            .data = ArrayList(ArrayList(i64)).empty,
            .allocator = self.allocator,
        };

        for (self.data.items) |row| {
            var new_row = ArrayList(i64).empty;
            for (row.items) |val| {
                try new_row.append(self.allocator, val);
            }
            try new_mat.data.append(self.allocator, new_row);
        }

        return new_mat;
    }

    pub fn printMatrix(self: *const Self, w: *std.Io.Writer) !void {
        for (self.data.items) |row| {
            for (row.items, 0..) |val, j| {
                if (j > 0) try w.print(" ", .{});
                try w.print("{d:>5}", .{@as(u64, @intCast(val))}); // signed ints print a leading + in Zig 0.17; entries are non-negative
            }
            try w.print("\n", .{});
        }
    }

    pub fn size(self: *const Self) usize {
        return self.data.items.len;
    }

    pub fn pow(self: *const Self, n: u32) !Self {
        const mat_size = self.size();
        var aux_data = try self.clone();

        // Initialize identity matrix
        var ans = try Self.init(self.allocator, mat_size);
        for (0..mat_size) |i| {
            ans.data.items[i].items[i] = 1;
        }

        var b = n;
        while (b > 0) {
            if (b & 1 > 0) {
                // ans = ans * aux
                var tmp = try Self.init(self.allocator, mat_size);

                for (0..mat_size) |i| {
                    for (0..mat_size) |j| {
                        tmp.data.items[i].items[j] = 0;
                        for (0..mat_size) |k| {
                            tmp.data.items[i].items[j] += ans.data.items[i].items[k] * aux_data.data.items[k].items[j];
                        }
                    }
                }

                // Copy tmp to ans
                for (0..mat_size) |i| {
                    for (0..mat_size) |j| {
                        ans.data.items[i].items[j] = tmp.data.items[i].items[j];
                    }
                }
            }

            b >>= 1;
            if (b > 0) {
                // aux = aux * aux
                var tmp = try Self.init(self.allocator, mat_size);

                for (0..mat_size) |i| {
                    for (0..mat_size) |j| {
                        tmp.data.items[i].items[j] = 0;
                        for (0..mat_size) |k| {
                            tmp.data.items[i].items[j] += aux_data.data.items[i].items[k] * aux_data.data.items[k].items[j];
                        }
                    }
                }

                // Copy tmp to aux_data
                for (0..mat_size) |i| {
                    for (0..mat_size) |j| {
                        aux_data.data.items[i].items[j] = tmp.data.items[i].items[j];
                    }
                }
            }
        }

        return ans;
    }
};

pub fn main(init: std.process.Init) !void {
    const allocator = init.arena.allocator();
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const matrix_data = [_][]const i64{
        &[_]i64{ 3, 2 },
        &[_]i64{ 2, 1 },
    };

    var sm = try SqMat.initWithData(allocator, &matrix_data);

    for (0..11) |i| {
        var result = try sm.pow(@intCast(i));
        try w.print("\n{d}:\n", .{i});
        try result.printMatrix(w);
    }
    try w.flush();
}
