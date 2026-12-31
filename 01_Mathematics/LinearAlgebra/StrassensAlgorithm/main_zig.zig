// Rosetta Code: Strassen's algorithm - https://rosettacode.org/wiki/Strassen's_algorithm
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 (unmanaged ArrayList, std.process.Init, std.Io.Writer). See ATTRIBUTION.md.
// The matrices print like main_py.py; the test matrices are built by a helper instead of the page's long append lists.
const std = @import("std");
const ArrayList = std.ArrayList;
const Allocator = std.mem.Allocator;

const Matrix = struct {
    data: ArrayList(ArrayList(f64)),
    rows: usize,
    cols: usize,
    allocator: Allocator,

    pub fn init(allocator: Allocator, data: ArrayList(ArrayList(f64))) !Matrix {
        const rows = data.items.len;
        const cols = if (rows > 0) data.items[0].items.len else 0;

        return Matrix{
            .data = data,
            .rows = rows,
            .cols = cols,
            .allocator = allocator,
        };
    }

    pub fn deinit(self: *Matrix) void {
        for (self.data.items) |*row| {
            row.deinit(self.allocator);
        }
        self.data.deinit(self.allocator);
    }

    // Builds a matrix from rows of numbers (the page appends every row by hand).
    pub fn fromRows(allocator: Allocator, comptime n: usize, values: [n][n]f64) !Matrix {
        var data: ArrayList(ArrayList(f64)) = .empty;
        try data.ensureTotalCapacity(allocator, n);
        for (values) |vrow| {
            var row: ArrayList(f64) = .empty;
            try row.appendSlice(allocator, &vrow);
            try data.append(allocator, row);
        }
        return try Matrix.init(allocator, data);
    }

    pub fn validateDimensions(self: Matrix, other: Matrix) !void {
        if (self.rows != other.rows or self.cols != other.cols) {
            return error.DimensionMismatch;
        }
    }

    pub fn validateMultiplication(self: Matrix, other: Matrix) !void {
        if (self.cols != other.rows) {
            return error.CannotMultiply;
        }
    }

    pub fn validateSquarePowerOfTwo(self: Matrix) !void {
        if (self.rows != self.cols) {
            return error.NotSquare;
        }
        if (self.rows == 0 or (self.rows & (self.rows - 1)) != 0) {
            return error.NotPowerOfTwo;
        }
    }

    pub fn add(self: Matrix, other: Matrix) !Matrix {
        try self.validateDimensions(other);

        var result_data: ArrayList(ArrayList(f64)) = .empty;
        try result_data.ensureTotalCapacity(self.allocator, self.rows);

        for (0..self.rows) |i| {
            var row: ArrayList(f64) = .empty;
            try row.ensureTotalCapacity(self.allocator, self.cols);

            for (0..self.cols) |j| {
                try row.append(self.allocator, self.data.items[i].items[j] + other.data.items[i].items[j]);
            }
            try result_data.append(self.allocator, row);
        }

        return try Matrix.init(self.allocator, result_data);
    }

    pub fn sub(self: Matrix, other: Matrix) !Matrix {
        try self.validateDimensions(other);

        var result_data: ArrayList(ArrayList(f64)) = .empty;
        try result_data.ensureTotalCapacity(self.allocator, self.rows);

        for (0..self.rows) |i| {
            var row: ArrayList(f64) = .empty;
            try row.ensureTotalCapacity(self.allocator, self.cols);

            for (0..self.cols) |j| {
                try row.append(self.allocator, self.data.items[i].items[j] - other.data.items[i].items[j]);
            }
            try result_data.append(self.allocator, row);
        }

        return try Matrix.init(self.allocator, result_data);
    }

    pub fn mul(self: Matrix, other: Matrix) !Matrix {
        try self.validateMultiplication(other);

        var result_data: ArrayList(ArrayList(f64)) = .empty;
        try result_data.ensureTotalCapacity(self.allocator, self.rows);

        for (0..self.rows) |i| {
            var row: ArrayList(f64) = .empty;
            try row.ensureTotalCapacity(self.allocator, other.cols);

            for (0..other.cols) |j| {
                var sum: f64 = 0.0;
                for (0..self.cols) |k| {
                    sum += self.data.items[i].items[k] * other.data.items[k].items[j];
                }
                try row.append(self.allocator, sum);
            }
            try result_data.append(self.allocator, row);
        }

        return try Matrix.init(self.allocator, result_data);
    }

    // Prints like Python: [[19, 22], [43, 50]]. With p = 0 every value is a whole number.
    pub fn toStringWithPrecision(self: Matrix, p: usize, allocator: Allocator) ![]u8 {
        var output: ArrayList(u8) = .empty;
        errdefer output.deinit(allocator);

        const pow = std.math.pow(f64, 10.0, @as(f64, @floatFromInt(p)));

        try output.append(allocator, '[');
        for (self.data.items, 0..) |row, ri| {
            try output.append(allocator, '[');
            for (row.items, 0..) |val, ci| {
                const r = @round(val * pow) / pow;
                const formatted = try std.fmt.allocPrint(allocator, "{d}", .{r});
                defer allocator.free(formatted);

                if (std.mem.eql(u8, formatted, "-0")) {
                    try output.append(allocator, '0');
                } else {
                    try output.appendSlice(allocator, formatted);
                }
                if (ci + 1 < row.items.len) try output.appendSlice(allocator, ", ");
            }
            try output.append(allocator, ']');
            if (ri + 1 < self.data.items.len) try output.appendSlice(allocator, ", ");
        }
        try output.append(allocator, ']');

        return output.toOwnedSlice(allocator);
    }

    fn params(r: usize, c: usize) [4][6]usize {
        return [4][6]usize{
            [_]usize{ 0, r, 0, c, 0, 0 },
            [_]usize{ 0, r, c, 2 * c, 0, c },
            [_]usize{ r, 2 * r, 0, c, r, 0 },
            [_]usize{ r, 2 * r, c, 2 * c, r, c },
        };
    }

    pub fn toQuarters(self: Matrix) ![4]Matrix {
        const r = self.rows / 2;
        const c = self.cols / 2;
        const p = Matrix.params(r, c);

        var quarters: [4]Matrix = undefined;

        for (0..4) |k| {
            var q_data: ArrayList(ArrayList(f64)) = .empty;
            try q_data.ensureTotalCapacity(self.allocator, r);

            for (p[k][0]..p[k][1]) |i| {
                var row: ArrayList(f64) = .empty;
                try row.ensureTotalCapacity(self.allocator, c);

                for (p[k][2]..p[k][3]) |j| {
                    try row.append(self.allocator, self.data.items[i].items[j]);
                }
                try q_data.append(self.allocator, row);
            }

            quarters[k] = try Matrix.init(self.allocator, q_data);
        }

        return quarters;
    }

    pub fn fromQuarters(q: [4]Matrix, allocator: Allocator) !Matrix {
        const r = q[0].rows;
        const c = q[0].cols;
        const p = Matrix.params(r, c);
        const rows = r * 2;
        const cols = c * 2;

        var m_data: ArrayList(ArrayList(f64)) = .empty;
        try m_data.ensureTotalCapacity(allocator, rows);

        for (0..rows) |_| {
            var row: ArrayList(f64) = .empty;
            try row.ensureTotalCapacity(allocator, cols);
            for (0..cols) |_| {
                try row.append(allocator, 0.0);
            }
            try m_data.append(allocator, row);
        }

        for (0..4) |k| {
            for (p[k][0]..p[k][1]) |i| {
                for (p[k][2]..p[k][3]) |j| {
                    m_data.items[i].items[j] = q[k].data.items[i - p[k][4]].items[j - p[k][5]];
                }
            }
        }

        return try Matrix.init(allocator, m_data);
    }

    pub fn strassen(self: Matrix, other: Matrix) !Matrix {
        try self.validateSquarePowerOfTwo();
        try other.validateSquarePowerOfTwo();

        if (self.rows != other.rows or self.cols != other.cols) {
            return error.InvalidDimensions;
        }

        if (self.rows == 1) {
            return self.mul(other);
        }

        var qa = try self.toQuarters();
        defer for (&qa) |*q| q.deinit();

        var qb = try other.toQuarters();
        defer for (&qb) |*q| q.deinit();

        var t1 = try qa[1].sub(qa[3]);
        defer t1.deinit();
        var t2 = try qb[2].add(qb[3]);
        defer t2.deinit();
        var p1 = try t1.strassen(t2);
        defer p1.deinit();

        var t3 = try qa[0].add(qa[3]);
        defer t3.deinit();
        var t4 = try qb[0].add(qb[3]);
        defer t4.deinit();
        var p2 = try t3.strassen(t4);
        defer p2.deinit();

        var t5 = try qa[0].sub(qa[2]);
        defer t5.deinit();
        var t6 = try qb[0].add(qb[1]);
        defer t6.deinit();
        var p3 = try t5.strassen(t6);
        defer p3.deinit();

        var t7 = try qa[0].add(qa[1]);
        defer t7.deinit();
        var p4 = try t7.strassen(qb[3]);
        defer p4.deinit();

        var t8 = try qb[1].sub(qb[3]);
        defer t8.deinit();
        var p5 = try qa[0].strassen(t8);
        defer p5.deinit();

        var t9 = try qb[2].sub(qb[0]);
        defer t9.deinit();
        var p6 = try qa[3].strassen(t9);
        defer p6.deinit();

        var t10 = try qa[2].add(qa[3]);
        defer t10.deinit();
        var p7 = try t10.strassen(qb[0]);
        defer p7.deinit();

        var q: [4]Matrix = undefined;

        // q[0] = p1 + p2 - p4 + p6
        var ta = try p1.add(p2);
        defer ta.deinit();
        var tb = try ta.sub(p4);
        defer tb.deinit();
        q[0] = try tb.add(p6);

        // q[1] = p4 + p5
        q[1] = try p4.add(p5);

        // q[2] = p6 + p7
        q[2] = try p6.add(p7);

        // q[3] = p2 - p3 + p5 - p7
        var tc = try p2.sub(p3);
        defer tc.deinit();
        var td = try tc.add(p5);
        defer td.deinit();
        q[3] = try td.sub(p7);

        defer for (&q) |*quarter| quarter.deinit();

        return Matrix.fromQuarters(q, self.allocator);
    }
};

pub fn main(init: std.process.Init) !void {
    const allocator = init.gpa;

    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    var a = try Matrix.fromRows(allocator, 2, .{ .{ 1.0, 2.0 }, .{ 3.0, 4.0 } });
    defer a.deinit();
    var b = try Matrix.fromRows(allocator, 2, .{ .{ 5.0, 6.0 }, .{ 7.0, 8.0 } });
    defer b.deinit();
    var c = try Matrix.fromRows(allocator, 4, .{
        .{ 1.0, 1.0, 1.0, 1.0 },
        .{ 2.0, 4.0, 8.0, 16.0 },
        .{ 3.0, 9.0, 27.0, 81.0 },
        .{ 4.0, 16.0, 64.0, 256.0 },
    });
    defer c.deinit();
    var d = try Matrix.fromRows(allocator, 4, .{
        .{ 4.0, -3.0, 4.0 / 3.0, -1.0 / 4.0 },
        .{ -13.0 / 3.0, 19.0 / 4.0, -7.0 / 3.0, 11.0 / 24.0 },
        .{ 3.0 / 2.0, -2.0, 7.0 / 6.0, -1.0 / 4.0 },
        .{ -1.0 / 6.0, 1.0 / 4.0, -1.0 / 6.0, 1.0 / 24.0 },
    });
    defer d.deinit();
    var e = try Matrix.fromRows(allocator, 4, .{
        .{ 1.0, 2.0, 3.0, 4.0 },
        .{ 5.0, 6.0, 7.0, 8.0 },
        .{ 9.0, 10.0, 11.0, 12.0 },
        .{ 13.0, 14.0, 15.0, 16.0 },
    });
    defer e.deinit();
    var f = try Matrix.fromRows(allocator, 4, .{
        .{ 1.0, 0.0, 0.0, 0.0 },
        .{ 0.0, 1.0, 0.0, 0.0 },
        .{ 0.0, 0.0, 1.0, 0.0 },
        .{ 0.0, 0.0, 0.0, 1.0 },
    });
    defer f.deinit();

    try w.print("Naive matrix multiplication:\n", .{});
    var ab = try a.mul(b);
    defer ab.deinit();
    const ab_str = try ab.toStringWithPrecision(0, allocator);
    defer allocator.free(ab_str);
    try w.print("  a * b = {s}\n", .{ab_str});
    var cd = try c.mul(d);
    defer cd.deinit();
    const cd_str = try cd.toStringWithPrecision(0, allocator);
    defer allocator.free(cd_str);
    try w.print("  c * d = {s}\n", .{cd_str});
    var ef = try e.mul(f);
    defer ef.deinit();
    const ef_str = try ef.toStringWithPrecision(0, allocator);
    defer allocator.free(ef_str);
    try w.print("  e * f = {s}\n", .{ef_str});

    try w.print("Strassen's matrix multiplication:\n", .{});
    var ab_s = try a.strassen(b);
    defer ab_s.deinit();
    const ab_s_str = try ab_s.toStringWithPrecision(0, allocator);
    defer allocator.free(ab_s_str);
    try w.print("  a * b = {s}\n", .{ab_s_str});
    var cd_s = try c.strassen(d);
    defer cd_s.deinit();
    const cd_s_str = try cd_s.toStringWithPrecision(0, allocator);
    defer allocator.free(cd_s_str);
    try w.print("  c * d = {s}\n", .{cd_s_str});
    var ef_s = try e.strassen(f);
    defer ef_s.deinit();
    const ef_s_str = try ef_s.toStringWithPrecision(0, allocator);
    defer allocator.free(ef_s_str);
    try w.print("  e * f = {s}\n", .{ef_s_str});

    try w.flush();
}
