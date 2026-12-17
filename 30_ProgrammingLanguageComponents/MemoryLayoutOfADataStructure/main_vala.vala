// Rosetta Code: Memory layout of a data structure - https://rosettacode.org/wiki/Memory_layout_of_a_data_structure
// Transliterated from main_go.go (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// One bit per pin in a uint16, like the Go version; the struct shows nine bool fields (Vala's bool is a C gboolean).
struct Rs232Bools {
    public bool cd;
    public bool rd;
    public bool td;
    public bool dtr;
    public bool sg;
    public bool dsr;
    public bool rts;
    public bool cts;
    public bool ri;
}

void main() {
    uint16 word = (1 << 8) | (1 << 2) | (1 << 0); // RI, TD, CD
    string[] names = { "CD", "RD", "TD", "DTR", "SG", "DSR", "RTS", "CTS", "RI" };
    print("RS-232 9-pin plug as a Vala uint16, one bit per pin\n");
    print("size: %zu bytes\n", sizeof(uint16));
    print("size as nine bool fields: %zu bytes\n", sizeof(Rs232Bools));
    print("word: 0x%04x\n", word);
    string[] parts = {};
    for (int i = 0; i < 9; i++) {
        parts += "%s=%d".printf(names[i], (word >> i) & 1);
    }
    print("%s\n", string.joinv(" ", parts));
}
