// Rosetta Code: SHA-256 - https://rosettacode.org/wiki/SHA-256
// Transliterated from main_c.c (Rosetta Code has no C3 solution); SHA-256 comes from std::hash::sha256. Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io, std::hash::sha256;

fn void main()
{
    char[32] digest = sha256::hash("Rosetta code");
    foreach (b : digest) io::printf("%02x", b);
    io::printn();
}
