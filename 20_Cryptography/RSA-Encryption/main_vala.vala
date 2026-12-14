// Rosetta Code: RSA code - https://rosettacode.org/wiki/RSA_code
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// GLib has no big integer, so this file holds the minimal arithmetic the task needs: a 192-bit unsigned number
// (6 x 32-bit limbs) with add, subtract, compare, multiply and divide by a small number, and modular multiplication
// by double-and-add (n is 143 bits, so every sum stays below 2^144).
const int LIMBS = 6;

uint32[] big_new () {
    return new uint32[LIMBS];
}

// x = x * m + a
void mul_small_add (uint32[] x, uint32 m, uint32 a) {
    uint64 carry = a;
    for (int i = 0; i < LIMBS; i++) {
        uint64 t = (uint64) x[i] * m + carry;
        x[i] = (uint32) (t & 0xffffffff);
        carry = t >> 32;
    }
}

// x = x / m, returns the remainder
uint32 divmod_small (uint32[] x, uint32 m) {
    uint64 rem = 0;
    for (int i = LIMBS - 1; i >= 0; i--) {
        uint64 t = (rem << 32) | x[i];
        x[i] = (uint32) (t / m);
        rem = t % m;
    }
    return (uint32) rem;
}

bool is_zero (uint32[] x) {
    for (int i = 0; i < LIMBS; i++) {
        if (x[i] != 0) return false;
    }
    return true;
}

int cmp (uint32[] a, uint32[] b) {
    for (int i = LIMBS - 1; i >= 0; i--) {
        if (a[i] != b[i]) return a[i] < b[i] ? -1 : 1;
    }
    return 0;
}

uint32[] add (uint32[] a, uint32[] b) {
    uint32[] r = big_new ();
    uint64 carry = 0;
    for (int i = 0; i < LIMBS; i++) {
        uint64 t = (uint64) a[i] + b[i] + carry;
        r[i] = (uint32) (t & 0xffffffff);
        carry = t >> 32;
    }
    return r;
}

uint32[] sub (uint32[] a, uint32[] b) { // a >= b
    uint32[] r = big_new ();
    int64 borrow = 0;
    for (int i = 0; i < LIMBS; i++) {
        int64 t = (int64) a[i] - (int64) b[i] - borrow;
        borrow = t < 0 ? 1 : 0;
        r[i] = (uint32) (t & 0xffffffff);
    }
    return r;
}

uint32[] addmod (uint32[] a, uint32[] b, uint32[] n) { // a, b < n
    uint32[] s = add (a, b);
    if (cmp (s, n) >= 0) s = sub (s, n);
    return s;
}

uint32[] mulmod (uint32[] a, uint32[] b, uint32[] n) {
    uint32[] r = big_new ();
    for (int i = LIMBS * 32 - 1; i >= 0; i--) {
        r = addmod (r, r, n);
        if (((b[i / 32] >> (i % 32)) & 1) == 1) r = addmod (r, a, n);
    }
    return r;
}

uint32[] powmod (uint32[] base_in, uint32[] exp_in, uint32[] n) {
    uint32[] bs = base_in[0:LIMBS];
    uint32[] ex = exp_in[0:LIMBS];
    uint32[] result = big_new ();
    result[0] = 1;
    while (!is_zero (ex)) {
        if ((ex[0] & 1) == 1) result = mulmod (result, bs, n);
        bs = mulmod (bs, bs, n);
        divmod_small (ex, 2);
    }
    return result;
}

uint32[] parse_dec (string s) {
    uint32[] r = big_new ();
    for (int i = 0; i < s.length; i++) mul_small_add (r, 10, (uint32) (s[i] - '0'));
    return r;
}

string to_dec (uint32[] v) {
    uint32[] x = v[0:LIMBS];
    var sb = new StringBuilder ();
    do {
        sb.prepend_c ((char) ('0' + divmod_small (x, 10)));
    } while (!is_zero (x));
    return sb.str;
}

void show (string label, string value) {
    print ("%-24s %s\n", label, value);
}

void main () {
    uint32[] n = parse_dec ("9516311845790656153499716760847001433441357"); // p*q = modulus
    uint32[] e = parse_dec ("65537");
    uint32[] d = parse_dec ("5617843187844953170308463622230283376298685");

    string message = "Rosetta Code!";
    show ("message", message);

    var hex = new StringBuilder ("b'");
    uint32[] pt = big_new ();
    for (int i = 0; i < message.length; i++) {
        uint8 c = (uint8) message[i];
        hex.append ("%02x".printf (c));
        mul_small_add (pt, 256, c);
    }
    hex.append ("'");
    show ("hex data", hex.str);

    show ("plain text integer", to_dec (pt));
    if (cmp (pt, n) > 0) {
        print ("plain text too large for key\n");
        return;
    }

    uint32[] ct = powmod (pt, e, n);
    show ("encrypted text integer", to_dec (ct));

    uint32[] dt = powmod (ct, d, n);
    show ("decrypted text integer", to_dec (dt));

    var bytes = new StringBuilder ();
    while (!is_zero (dt)) bytes.prepend_c ((char) divmod_small (dt, 256));
    show ("message", bytes.str);
}
