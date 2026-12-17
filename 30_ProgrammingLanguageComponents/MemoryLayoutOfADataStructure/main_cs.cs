// Rosetta Code: Memory layout of a data structure - https://rosettacode.org/wiki/Memory_layout_of_a_data_structure
// Transliterated from main_go.go (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// One bit per pin in a ushort flags enum, like the Go version; the struct shows nine bool fields.
using System;
using System.Runtime.CompilerServices;

var p = Rs232P9.RI | Rs232P9.TD | Rs232P9.CD;
Console.WriteLine("RS-232 9-pin plug as a C# [Flags] enum over ushort");
Console.WriteLine($"size: {Unsafe.SizeOf<Rs232P9>()} bytes");
Console.WriteLine($"size as nine bool fields: {Unsafe.SizeOf<Rs232Bools>()} bytes");
Console.WriteLine($"word: 0x{(ushort)p:x4}");
string[] names = { "CD", "RD", "TD", "DTR", "SG", "DSR", "RTS", "CTS", "RI" };
var parts = new string[9];
for (int i = 0; i < 9; i++) parts[i] = $"{names[i]}={(((ushort)p >> i) & 1)}";
Console.WriteLine(string.Join(" ", parts));

[Flags]
enum Rs232P9 : ushort
{
    CD = 1 << 0,
    RD = 1 << 1,
    TD = 1 << 2,
    DTR = 1 << 3,
    SG = 1 << 4,
    DSR = 1 << 5,
    RTS = 1 << 6,
    CTS = 1 << 7,
    RI = 1 << 8,
}

struct Rs232Bools
{
    public bool cd, rd, td, dtr, sg, dsr, rts, cts, ri;
}
