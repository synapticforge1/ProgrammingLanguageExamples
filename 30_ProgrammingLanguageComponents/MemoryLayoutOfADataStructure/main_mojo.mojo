# Rosetta Code: Memory layout of a data structure - https://rosettacode.org/wiki/Memory_layout_of_a_data_structure
# Transliterated from main_rs.rs (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: Mojo 1.2 has no bit-field structs (no `int x : 1`, no ctypes), so the nine pins are bits of a UInt16 flag word,
# and a struct of nine Bool fields shows the byte-per-field layout; size_of reports Mojo's real sizes.
from std.sys import size_of


struct Rs232P9(Copyable, Movable):
    var word: UInt16

    comptime CD: UInt16 = 1 << 0
    comptime RD: UInt16 = 1 << 1
    comptime TD: UInt16 = 1 << 2
    comptime DTR: UInt16 = 1 << 3
    comptime SG: UInt16 = 1 << 4
    comptime DSR: UInt16 = 1 << 5
    comptime RTS: UInt16 = 1 << 6
    comptime CTS: UInt16 = 1 << 7
    comptime RI: UInt16 = 1 << 8

    def __init__(out self, word: UInt16):
        self.word = word


struct Rs232Bools(Copyable, Movable):
    var cd: Bool
    var rd: Bool
    var td: Bool
    var dtr: Bool
    var sg: Bool
    var dsr: Bool
    var rts: Bool
    var cts: Bool
    var ri: Bool

    def __init__(out self):
        self.cd = False
        self.rd = False
        self.td = False
        self.dtr = False
        self.sg = False
        self.dsr = False
        self.rts = False
        self.cts = False
        self.ri = False


def main() raises:
    var p = Rs232P9(Rs232P9.RI | Rs232P9.TD | Rs232P9.CD)
    print("RS-232 9-pin plug as a Mojo struct holding a UInt16 flag word")
    print("size:", size_of[Rs232P9](), "bytes")
    print("size as nine Bool fields:", size_of[Rs232Bools](), "bytes")
    var h = String(hex(Int(p.word)))
    var digits = String(h[byte=2:h.byte_length()])
    while digits.byte_length() < 4:
        digits = "0" + digits
    print("word: 0x" + digits)
    var names: List[String] = ["CD", "RD", "TD", "DTR", "SG", "DSR", "RTS", "CTS", "RI"]
    var parts: List[String] = []
    for i in range(len(names)):
        parts.append(names[i] + "=" + String(Int((p.word >> UInt16(i)) & 1)))
    print(" ".join(parts))
