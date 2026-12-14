// Rosetta Code: RSA code - https://rosettacode.org/wiki/RSA_code
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// std::math::bigint does the big-number work; its mod_pow crashes in 0.8.7 (barrett_reduction), so powmod below is square-and-multiply with %.
import std::io, std::math::bigint;

fn void show(String label, String value)
{
    io::printf("%s", label);
    for (usz i = label.len; i < 24; i++) io::printf(" ");
    io::printfn(" %s", value);
}

fn void main()
{
    BigInt n;
    BigInt e;
    BigInt d;
    n.init_string_radix("9516311845790656153499716760847001433441357", 10)!!; // p*q = modulus
    e.init_string_radix("65537", 10)!!;
    d.init_string_radix("5617843187844953170308463622230283376298685", 10)!!;

    String message = "Rosetta Code!";
    show("message", message);

    DString hex;
    hex.append("b'");
    BigInt pt = bigint::from_int(0);
    BigInt b256 = bigint::from_int(256);
    foreach (c : message)
    {
        hex.appendf("%02x", c);
        pt = pt * b256 + bigint::from_int((int128)c);
    }
    hex.append("'");
    show("hex data", hex.str_view());

    show("plain text integer", pt.to_string(tmem));

    BigInt ct = powmod(pt, e, n);
    show("encrypted text integer", ct.to_string(tmem));

    BigInt dt = powmod(ct, d, n);
    show("decrypted text integer", dt.to_string(tmem));

    // the number back to bytes: two hex digits per byte
    String dh = dt.to_string_with_radix(16, tmem);
    if (dh.len % 2 == 1) dh = string::tformat("0%s", dh);
    DString text;
    for (usz i = 0; i < dh.len; i += 2)
    {
        text.append_char((char)(hexval(dh[i]) * 16 + hexval(dh[i + 1])));
    }
    show("message", text.str_view());
}

fn int hexval(char c)
{
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return c - 'a' + 10;
    return c - 'A' + 10;
}

fn BigInt powmod(BigInt base, BigInt exp, BigInt mod)
{
    BigInt result = bigint::from_int(1);
    BigInt zero = bigint::from_int(0);
    base = base % mod;
    while (exp != zero)
    {
        if (exp.is_odd()) result = (result * base) % mod;
        base = (base * base) % mod;
        exp = exp >> 1;
    }
    return result;
}
