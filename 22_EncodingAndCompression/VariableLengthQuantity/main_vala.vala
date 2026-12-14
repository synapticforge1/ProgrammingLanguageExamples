// Rosetta Code: Variable-length quantity - https://rosettacode.org/wiki/Variable-length_quantity
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
uint8[] to_seq(uint64 x) {
    int i;
    for (i = 9; i > 0; i--) {
        if ((x & (((uint64) 127) << (i * 7))) != 0) break;
    }
    var outb = new uint8[i + 1];
    for (int j = 0; j <= i; j++) {
        outb[j] = (uint8) (((x >> ((i - j) * 7)) & 127) | 128);
    }
    outb[i] ^= 128;
    return outb;
}

uint64 from_seq(uint8[] seq) {
    uint64 r = 0;
    foreach (uint8 b in seq) {
        r = (r << 7) | (uint64) (b & 127);
        if ((b & 128) == 0) break;
    }
    return r;
}

// Printing for the shared output: octets as groups of eight bits joined by '_'.
string octet_bits(uint b) {
    var sb = new StringBuilder();
    for (int k = 7; k >= 0; k--) sb.append(((b >> k) & 1) == 1 ? "1" : "0");
    return sb.str;
}

string pad_left(string s, int width) {
    return string.nfill(int.max(0, width - s.length), ' ') + s;
}

string bin_string(uint64 x) {
    int n = 1;
    while (n < 8 && (x >> (8 * n)) != 0) n++;
    var sb = new StringBuilder();
    for (int i = n - 1; i >= 0; i--) {
        if (i != n - 1) sb.append_c('_');
        sb.append(octet_bits((uint) ((x >> (8 * i)) & 255)));
    }
    return sb.str;
}

// Most significant group first, continuation flag set on all but the first octet.
string vlq_string(uint8[] seq) {
    var sb = new StringBuilder();
    for (int i = 0; i < seq.length; i++) {
        if (i > 0) sb.append_c('_');
        sb.append(octet_bits((seq[i] & 127) | (i > 0 ? 128 : 0)));
    }
    return sb.str;
}

void main() {
    uint64[] xs = { 254, 255, 256, 257, 65534, 65535, 65536, 65537, 0x200000, 0x1fffff };
    foreach (uint64 x in xs) {
        var s = to_seq(x);
        print("int: %s bin: %s vlq: %s vlq->int: %s\n",
              pad_left(x.to_string(), 7), pad_left(bin_string(x), 26),
              pad_left(vlq_string(s), 35), pad_left(from_seq(s).to_string(), 7));
    }
}
