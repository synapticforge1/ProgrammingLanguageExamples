// Rosetta Code: SHA-256 Merkle tree - https://rosettacode.org/wiki/SHA-256_Merkle_tree
// Transliterated from main_c.c (Rosetta Code has no D solution); SHA-256 comes from std.digest.sha. Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;
import std.file : read;
import std.digest.sha : sha256Of;
import std.digest : toHexString, LetterCase;

enum blockSize = 1024;

ubyte[] sha256MerkleTree(const(ubyte)[] data)
{
    ubyte[32][] hashes;
    for (size_t pos = 0; pos < data.length; pos += blockSize)
    {
        size_t end = pos + blockSize;
        if (end > data.length) end = data.length;
        hashes ~= sha256Of(data[pos .. end]);
    }
    size_t length = hashes.length;
    if (length == 0)
        return null;
    while (length > 1)
    {
        size_t j = 0;
        for (size_t i = 0; i < length; i += 2, ++j)
        {
            if (i + 1 < length)
            {
                ubyte[64] pair;
                pair[0 .. 32] = hashes[i][];
                pair[32 .. 64] = hashes[i + 1][];
                hashes[j] = sha256Of(pair[]);
            }
            else
            {
                hashes[j] = hashes[i];
            }
        }
        length = j;
    }
    return hashes[0].dup;
}

void main(string[] args)
{
    string filename = args.length > 1 ? args[1] : "rsc/title.png";
    auto data = cast(const(ubyte)[]) read(filename);
    auto digest = sha256MerkleTree(data);
    if (digest !is null)
        writeln(toHexString!(LetterCase.lower)(digest));
}
