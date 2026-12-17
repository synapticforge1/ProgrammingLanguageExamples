// Rosetta Code: Memory layout of a data structure - https://rosettacode.org/wiki/Memory_layout_of_a_data_structure
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

// A bitstruct has exact bit positions over a ushort. C3 has no sizeof for a bitstruct, so the size is the
// distance between two elements of an array of them.
bitstruct Rs232P9 : ushort
{
    bool cd  : 0;
    bool rd  : 1;
    bool td  : 2;
    bool dtr : 3;
    bool sg  : 4;
    bool dsr : 5;
    bool rts : 6;
    bool cts : 7;
    bool ri  : 8;
}

fn int bit(bool b) => b ? 1 : 0;

fn void main()
{
    Rs232P9 p;
    p.cd = true;
    p.td = true;
    p.ri = true;
    ushort word = (ushort)p;
    Rs232P9[2] pair;
    io::printn("RS-232 9-pin plug as a C3 bitstruct over ushort");
    io::printfn("size: %d bytes (the distance between two array elements)", (usz)((char*)&pair[1] - (char*)&pair[0]));
    io::printfn("word: 0x%04x", word);
    io::printfn("CD=%d RD=%d TD=%d DTR=%d SG=%d DSR=%d RTS=%d CTS=%d RI=%d",
        bit(p.cd), bit(p.rd), bit(p.td), bit(p.dtr), bit(p.sg), bit(p.dsr), bit(p.rts), bit(p.cts), bit(p.ri));
}
