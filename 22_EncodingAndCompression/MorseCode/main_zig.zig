// Rosetta Code: Morse code - https://rosettacode.org/wiki/Morse_code
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const e_ms: u32 = 50; // element time in ms
const freq: u32 = 1280; // tone frequency in Hz
const rate: u32 = 44100;

const ascii = "!\"$'()+,-./0123456789:;=?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]_";
const codes = [_][]const u8{
    "---.",  ".-..-.", "...-..-", ".----.", "-.--.", "-.--.-", ".-.-.", "--..--", "-....-", ".-.-.-", "-..-.",
    "-----", ".----",  "..---",   "...--",  "....-", ".....",  "-....", "--...",  "---..",  "----.",
    "---...", "-.-.-.", "-...-",  "..--..", ".--.-.",
    ".-",    "-...",   "-.-.",    "-..",    ".",     "..-.",   "--.",   "....",   "..",     ".---",
    "-.-",  ".-..",   "--",      "-.",     "---",   ".--.",   "--.-",  ".-.",    "...",    "-",
    "..-",  "...-",   ".--",     "-..-",   "-.--",  "--..",
    "-.--.", "-.--.-", "..--.-",
};

var audio: [700000]i16 = undefined;
var n_audio: usize = 0;
var wav: [44 + 1400000]u8 = undefined;

// Integer-only samples (a triangle wave) so every language writes the same bytes.
fn generateSegment(frequency: u32, duration_ms: u32) void {
    const count = rate * duration_ms / 1000;
    var i: u32 = 0;
    while (i < count) : (i += 1) {
        var s: i32 = 0;
        if (frequency != 0) {
            const p: i32 = @intCast(i * frequency % rate);
            const q: i32 = if (p < 11025) p else if (p < 33075) 22050 - p else p - @as(i32, @intCast(rate));
            s = 2 * q;
        }
        audio[n_audio] = @intCast(s);
        n_audio += 1;
    }
}

fn put(pos: *usize, v: u32, bytes: usize) void {
    var i: usize = 0;
    while (i < bytes) : (i += 1) {
        wav[pos.*] = @truncate(v >> @intCast(8 * i));
        pos.* += 1;
    }
}

fn putStr(pos: *usize, s: []const u8) void {
    @memcpy(wav[pos.* .. pos.* + s.len], s);
    pos.* += s.len;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const message = "The red fox chased the black sheep.";
    try w.print("Message: {s}\n", .{message});
    var words = std.mem.splitScalar(u8, message, ' ');
    while (words.next()) |word| {
        for (word) |c0| {
            const c = std.ascii.toUpper(c0);
            const code: []const u8 = if (std.mem.indexOfScalar(u8, ascii, c)) |x| codes[x] else "?";
            try w.print("{s} ", .{code});
            for (code) |element| {
                generateSegment(freq, if (element == '-') 3 * e_ms else e_ms);
                generateSegment(0, e_ms); // gap inside a letter (1E)
            }
            generateSegment(0, 2 * e_ms); // gap between letters (3E in all)
        }
        generateSegment(0, 4 * e_ms); // gap between words (7E in all)
        try w.print("   ", .{});
    }
    try w.print("\n", .{});

    // RIFF/WAVE, PCM, 16-bit mono
    const data: u32 = @intCast(n_audio * 2);
    var pos: usize = 0;
    putStr(&pos, "RIFF");
    put(&pos, 36 + data, 4);
    putStr(&pos, "WAVEfmt ");
    put(&pos, 16, 4);
    put(&pos, 1, 2);
    put(&pos, 1, 2);
    put(&pos, rate, 4);
    put(&pos, rate * 2, 4);
    put(&pos, 2, 2);
    put(&pos, 16, 2);
    putStr(&pos, "data");
    put(&pos, data, 4);
    for (audio[0..n_audio]) |s| put(&pos, @as(u16, @bitCast(s)), 2);
    var sum: u32 = 0;
    for (wav[0..pos]) |b| sum += b;
    try std.Io.Dir.cwd().writeFile(init.io, .{ .sub_path = "morse.wav", .data = wav[0..pos] });
    try w.print("Wrote morse.wav: {d} bytes, checksum {d}\n", .{ pos, sum });
    try w.flush();
}
