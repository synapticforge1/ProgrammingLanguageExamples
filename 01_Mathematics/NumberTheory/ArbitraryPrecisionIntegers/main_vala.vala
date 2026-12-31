// Rosetta Code: Arbitrary-precision integers (included) - https://rosettacode.org/wiki/Arbitrary-precision_integers_(included)
// Transliterated from main_py.py (Rosetta Code has no Vala solution); Vala's GLib has no big integer, so the power uses a small digit-array integer (base 10^9 limbs). Task text: GFDL 1.3. See ATTRIBUTION.md.
const uint64 BASE = 1000000000;

// little-endian base-10^9 limbs
uint32[] square (uint32[] a) {
    int n = a.length;
    var r = new uint32[n * 2];
    for (int i = 0; i < n; i++) {
        uint64 carry = 0;
        uint64 ai = a[i];
        for (int j = 0; j < n; j++) {
            uint64 cur = (uint64) r[i + j] + ai * (uint64) a[j] + carry;
            r[i + j] = (uint32) (cur % BASE);
            carry = cur / BASE;
        }
        r[i + n] = (uint32) carry;
    }
    int len = n * 2;
    while (len > 1 && r[len - 1] == 0) {
        len--;
    }
    var res = new uint32[len];
    for (int i = 0; i < len; i++) {
        res[i] = r[i];
    }
    return res;
}

void main () {
    var a = new uint32[1];
    a[0] = 5;
    for (int i = 0; i < 18; i++) {   // 5^(2^18) = 5^(4^(3^2))
        a = square (a);
    }
    var sb = new StringBuilder ();
    sb.append (a[a.length - 1].to_string ());
    for (int i = a.length - 2; i >= 0; i--) {
        sb.append ("%09u".printf (a[i]));
    }
    string s = sb.str;
    print ("5**4**3**2 = %s...%s and has %d digits\n", s.substring (0, 20), s.substring (s.length - 20), s.length);
}
