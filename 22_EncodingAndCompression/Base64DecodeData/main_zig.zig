// Rosetta Code: Base64 decode data - https://rosettacode.org/wiki/Base64_decode_data
// Based on the Rosetta Code Zig solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
const std = @import("std");
const Base64Decoder = std.base64.standard.Decoder;
pub fn main(init: std.process.Init) !void {
    const io = init.io;
    var stdout_wr = std.Io.File.stdout().writer(io, &.{});
    const input = "VG8gZXJyIGlzIGh1bWFuLCBidXQgdG8gcmVhbGx5IGZvdWwgdGhpbmdzIHVwIHlvdSBuZWVkIGEgY29tcHV0ZXIuCiAgICAtLSBQYXVsIFIuIEVocmxpY2g=";

    var out: [try Base64Decoder.calcSizeForSlice(input)]u8 = undefined;
    try Base64Decoder.decode(&out, input);
    try stdout_wr.interface.print("{s}\n", .{&out});
}
