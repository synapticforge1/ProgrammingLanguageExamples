// Rosetta Code: Bilinear interpolation - https://rosettacode.org/wiki/Bilinear_interpolation
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D84): reads the 20x20 image rsc/test_image.ppm (plain-text PPM, made for this collection), scales it by 1.6, writes test_image_larger.ppm and prints a checksum of all output values.
// The new size, 32, is a power of two, so every interpolated value is exact in single and double precision and cutting it to an integer gives the same result everywhere.
const std = @import("std");

const Image = struct {
    width: usize,
    height: usize,
    pixels: [][3]u8,

    fn init(alloc: std.mem.Allocator, width: usize, height: usize) !Image {
        return .{ .width = width, .height = height, .pixels = try alloc.alloc([3]u8, width * height) };
    }

    // A plain-text PPM: P3, width, height, 255, then r g b per pixel.
    fn parse(alloc: std.mem.Allocator, text: []const u8) !Image {
        var fields = std.mem.tokenizeAny(u8, text, " \r\n");
        _ = fields.next(); // P3
        const width = try std.fmt.parseInt(usize, fields.next().?, 10);
        const height = try std.fmt.parseInt(usize, fields.next().?, 10);
        _ = fields.next(); // 255
        const image = try Image.init(alloc, width, height);
        for (image.pixels) |*p| {
            for (p) |*v| v.* = try std.fmt.parseInt(u8, fields.next().?, 10);
        }
        return image;
    }

    fn getPixel(self: Image, x: usize, y: usize) [3]u8 {
        return self.pixels[y * self.width + x];
    }

    fn putPixel(self: Image, x: usize, y: usize, rgb: [3]u8) void {
        self.pixels[y * self.width + x] = rgb;
    }

    fn format(self: Image, alloc: std.mem.Allocator) ![]const u8 {
        var out: std.ArrayList(u8) = .empty;
        try out.print(alloc, "P3\n{d} {d}\n255\n", .{ self.width, self.height });
        for (self.pixels, 1..) |p, i| {
            const end: u8 = if (i % self.width == 0) '\n' else ' ';
            try out.print(alloc, "{d} {d} {d}{c}", .{ p[0], p[1], p[2], end });
        }
        return out.items;
    }

    fn checksum(self: Image) u32 {
        var total: u32 = 0;
        for (self.pixels) |p| {
            for (p) |v| total = (total * 31 + v) % 1000003;
        }
        return total;
    }
};

fn lerp(s: f64, e: f64, t: f64) f64 {
    return s + (e - s) * t;
}

fn blerp(c00: u8, c10: u8, c01: u8, c11: u8, tx: f64, ty: f64) f64 {
    return lerp(lerp(@floatFromInt(c00), @floatFromInt(c10), tx), lerp(@floatFromInt(c01), @floatFromInt(c11), tx), ty);
}

fn toFloat(n: usize) f64 {
    return @floatFromInt(n);
}

fn scale(alloc: std.mem.Allocator, image: Image, scale_x: f64, scale_y: f64) !Image {
    const width = image.width;
    const height = image.height;
    const new_width: usize = @trunc(toFloat(width) * scale_x);
    const new_height: usize = @trunc(toFloat(height) * scale_y);
    const new_image = try Image.init(alloc, new_width, new_height);

    for (0..new_width) |x| {
        for (0..new_height) |y| {
            const gx = toFloat(x) / toFloat(new_width) * toFloat(width - 1);
            const gy = toFloat(y) / toFloat(new_height) * toFloat(height - 1);
            const gxi: usize = @trunc(gx);
            const gyi: usize = @trunc(gy);

            const c00 = image.getPixel(gxi, gyi);
            const c10 = image.getPixel(@min(gxi + 1, width - 1), gyi);
            const c01 = image.getPixel(gxi, @min(gyi + 1, height - 1));
            const c11 = image.getPixel(@min(gxi + 1, width - 1), @min(gyi + 1, height - 1));

            var rgb: [3]u8 = undefined;
            for (0..3) |i| {
                rgb[i] = @trunc(blerp(c00[i], c10[i], c01[i], c11[i], gx - toFloat(gxi), gy - toFloat(gyi)));
            }
            new_image.putPixel(x, y, rgb);
        }
    }
    return new_image;
}

pub fn main(init: std.process.Init) !void {
    const alloc = init.arena.allocator();
    const cwd = std.Io.Dir.cwd();
    const text = try cwd.readFileAlloc(init.io, "rsc/test_image.ppm", alloc, .unlimited);
    const image = try Image.parse(alloc, text);
    const image2 = try scale(alloc, image, 1.6, 1.6);
    try cwd.writeFile(init.io, .{ .sub_path = "test_image_larger.ppm", .data = try image2.format(alloc) });

    var buf: [256]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try w.print("Wrote test_image_larger.ppm: {d}x{d}, checksum {d}\n", .{ image2.width, image2.height, image2.checksum() });
    try w.flush();
}
