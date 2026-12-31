// Rosetta Code: SHA-256 Merkle tree - https://rosettacode.org/wiki/SHA-256_Merkle_tree
// Transliterated from main_c.c (Rosetta Code has no C3 solution); SHA-256 comes from std::hash::sha256. Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io, std::hash::sha256, std::collections::list;

const BLOCK_SIZE = 1024;
const DIGEST_LENGTH = 32;

fn void main()
{
    char[] data = file::load_temp("rsc/title.png")!!;
    List{char[DIGEST_LENGTH]} hashes;
    hashes.tinit();
    for (sz pos = 0; pos < data.len; pos += BLOCK_SIZE)
    {
        sz end = pos + BLOCK_SIZE;
        if (end > data.len) end = data.len;
        hashes.push(sha256::hash(data[pos:end - pos]));
    }
    sz length = hashes.len();
    if (length == 0) return;
    while (length > 1)
    {
        sz j = 0;
        for (sz i = 0; i < length; i += 2, ++j)
        {
            if (i + 1 < length)
            {
                char[2 * DIGEST_LENGTH] pair;
                pair[0:DIGEST_LENGTH] = hashes[i][..];
                pair[DIGEST_LENGTH:DIGEST_LENGTH] = hashes[i + 1][..];
                hashes[j] = sha256::hash(pair[..]);
            }
            else
            {
                hashes[j] = hashes[i];
            }
        }
        length = j;
    }
    foreach (b : hashes[0]) io::printf("%02x", b);
    io::printn();
}
