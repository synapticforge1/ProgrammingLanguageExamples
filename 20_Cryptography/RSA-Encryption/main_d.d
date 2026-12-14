// Rosetta Code: RSA code - https://rosettacode.org/wiki/RSA_code
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data (own powMod, as the RC page uses a separate module). See ATTRIBUTION.md.
import std.stdio, std.bigint, std.algorithm, std.range, std.format;

BigInt powMod(BigInt b, BigInt e, BigInt m) {
    BigInt r = 1;
    b %= m;
    while (e > 0) {
        if (e & 1) r = (r * b) % m;
        b = (b * b) % m;
        e >>= 1;
    }
    return r;
}

void show(string label, string value) {
    writeln(label, ' '.repeat(24 - label.length).array, ' ', value);
}

void main() {
    immutable txt = "Rosetta Code!";
    show("message", txt);
    string hex;
    foreach (c; txt) hex ~= format("%02x", cast(ubyte)c);
    show("hex data", "b'" ~ hex ~ "'");

    // A key set big enough to hold 16 bytes of plain text in a single block
    immutable BigInt n = BigInt("9516311845790656153499716760847001433441357");
    immutable BigInt e = BigInt(2) ^^ 16 + 1;
    immutable BigInt d = BigInt("5617843187844953170308463622230283376298685");

    // Convert plain text to a number.
    immutable txtN = reduce!q{ (a << 8) | uint(b) }(BigInt(0), txt);
    if (txtN >= n)
        return writeln("Plain text message too long");
    show("plain text integer", txtN.toDecimalString);

    // Encode a single number.
    immutable enc = powMod(txtN, e, n);
    show("encrypted text integer", enc.toDecimalString);

    // Decode a single number.
    auto dec = powMod(enc, d, n);
    show("decrypted text integer", dec.toDecimalString);

    // Convert number to text.
    char[] decTxt;
    for (; dec; dec >>= 8)
        decTxt ~= cast(char)(dec & 0xff).toInt;
    reverse(decTxt);
    show("message", decTxt.idup);
}
