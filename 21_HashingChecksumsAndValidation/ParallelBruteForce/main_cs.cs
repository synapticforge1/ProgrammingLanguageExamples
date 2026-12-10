// Rosetta Code: Parallel brute force - https://rosettacode.org/wiki/Parallel_brute_force
// Transliterated from main_java.java (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Security.Cryptography;
using System.Threading.Tasks;

string[] hashes = {
    "1115dd800feaacefdf481f1f9070374a2a81e27880f187396db67958b207cbad",
    "3a7bd3e2360a3d29eea436fcfb7e44c735d117c42d1c1835420b6b9942dd4f1b",
    "74e1bb62f8dabb8125a58852b63bdf6eaef667cb56ac7f7cdba6d7305c50a22f" };
byte[][] digests = Array.ConvertAll(hashes, Convert.FromHexString);
// found[m] is the password for hash m; each slot is written by at most one task.
string?[] found = new string?[hashes.Length];

// One parallel iteration per first letter.
Parallel.For(0, 26, a =>
{
    byte[] pw = { (byte)(97 + a), 97, 97, 97, 97 };
    byte[] digest = new byte[32];
    for (pw[1] = 97; pw[1] <= 122; pw[1]++)
        for (pw[2] = 97; pw[2] <= 122; pw[2]++)
            for (pw[3] = 97; pw[3] <= 122; pw[3]++)
                for (pw[4] = 97; pw[4] <= 122; pw[4]++)
                {
                    SHA256.HashData(pw, digest);
                    for (int m = 0; m < digests.Length; m++)
                        if (digest.AsSpan().SequenceEqual(digests[m]))
                            found[m] = System.Text.Encoding.ASCII.GetString(pw);
                }
});

// Print in the task's hash order, not in the order the tasks finish.
for (int m = 0; m < hashes.Length; m++)
    if (found[m] != null) Console.WriteLine($"{found[m]} => {hashes[m]}");
