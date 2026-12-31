// Rosetta Code: SHA-256 Merkle tree - https://rosettacode.org/wiki/SHA-256_Merkle_tree
// Transliterated from main_java.java (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.IO;
using System.Security.Cryptography;

static byte[]? Sha256MerkleTree(Stream input, int blockSize)
{
    var buffer = new byte[blockSize];
    var digests = new List<byte[]>();
    int bytes;
    while ((bytes = input.Read(buffer, 0, blockSize)) > 0)
        digests.Add(SHA256.HashData(buffer.AsSpan(0, bytes)));
    int length = digests.Count;
    if (length == 0)
        return null;
    while (length > 1)
    {
        int j = 0;
        for (int i = 0; i < length; i += 2, ++j)
        {
            var digest1 = digests[i];
            if (i + 1 < length)
            {
                var pair = new byte[digest1.Length + digests[i + 1].Length];
                digest1.CopyTo(pair, 0);
                digests[i + 1].CopyTo(pair, digest1.Length);
                digests[j] = SHA256.HashData(pair);
            }
            else
            {
                digests[j] = digest1;
            }
        }
        length = j;
    }
    return digests[0];
}

string filename = args.Length > 0 ? args[0] : "rsc/title.png";
using var input = File.OpenRead(filename);
var digest = Sha256MerkleTree(input, 1024);
if (digest != null)
    Console.WriteLine(Convert.ToHexString(digest).ToLowerInvariant());
