// Rosetta Code: Musical scale - https://rosettacode.org/wiki/Musical_scale
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const fs: u32 = 44100;
const note_samples: usize = 22050; // 500 ms
const fade_len: usize = 2205; // 50 ms
const names = [8][]const u8{ "C4", "D4", "E4", "F4", "G4", "A4", "B4", "C5" };
const semitones = [8]i32{ 0, 2, 4, 5, 7, 9, 11, 12 };

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const total = names.len * note_samples;
    const data_len: u32 = @intCast(total * 2);
    const wav = try init.gpa.alloc(u8, 44 + data_len);
    defer init.gpa.free(wav);
    @memcpy(wav[0..4], "RIFF");
    std.mem.writeInt(u32, wav[4..8], 36 + data_len, .little);
    @memcpy(wav[8..16], "WAVEfmt ");
    std.mem.writeInt(u32, wav[16..20], 16, .little);
    std.mem.writeInt(u16, wav[20..22], 1, .little);
    std.mem.writeInt(u16, wav[22..24], 1, .little);
    std.mem.writeInt(u32, wav[24..28], fs, .little);
    std.mem.writeInt(u32, wav[28..32], fs * 2, .little);
    std.mem.writeInt(u16, wav[32..34], 2, .little);
    std.mem.writeInt(u16, wav[34..36], 16, .little);
    @memcpy(wav[36..40], "data");
    std.mem.writeInt(u32, wav[40..44], data_len, .little);

    for (names, 0..) |name, k| {
        const freq: f64 = 440.0 * std.math.pow(f64, 2.0, @as(f64, @floatFromInt(semitones[k] - 9)) / 12.0);
        try w.print("{s} {d:.2}\n", .{ name, freq });
        for (0..note_samples) |i| {
            var s = @sin(freq * (@as(f64, @floatFromInt(i)) / @as(f64, @floatFromInt(fs))) * 2 * std.math.pi);
            if (i >= note_samples - fade_len) {
                s *= 1.0 - @as(f64, @floatFromInt(i - (note_samples - fade_len))) / @as(f64, @floatFromInt(fade_len - 1));
            }
            const v: i16 = @intFromFloat(s * 32767);
            std.mem.writeInt(i16, wav[44 + (k * note_samples + i) * 2 ..][0..2], v, .little);
        }
    }

    if (init.environ_map.get("EXAMPLE_BUILD_DIR")) |dir| {
        if (dir.len > 0) {
            const path = try std.fmt.allocPrint(init.gpa, "{s}/scale.wav", .{dir});
            defer init.gpa.free(path);
            try std.Io.Dir.cwd().writeFile(init.io, .{ .sub_path = path, .data = wav });
        }
    }
    try w.print("Samples: {d}\n", .{total});
    try w.print("WAV bytes: {d}\n", .{wav.len});
    try w.flush();
}
