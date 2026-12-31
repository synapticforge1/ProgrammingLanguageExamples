// Rosetta Code: Two's complement - https://rosettacode.org/wiki/Two's_complement
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
string bits (uint32 x) {
    var sb = new StringBuilder ();
    for (int i = 31; i >= 0; i--) {
        sb.append (((x >> i) & 1) == 1 ? "1" : "0");
    }
    return sb.str;
}

void main () {
    int32[] values = { 0, 1, -1, 42, -42, 2147483647, int32.MIN };
    foreach (int32 n in values) {
        uint32 b = (uint32) n;
        uint32 flipped = ~b;
        uint32 plus_one = flipped + 1;
        print ("n=%d bits=%s flipped=%s plus_one=%s result=%d\n", n, bits (b), bits (flipped), bits (plus_one), (int32) plus_one);
    }
}
