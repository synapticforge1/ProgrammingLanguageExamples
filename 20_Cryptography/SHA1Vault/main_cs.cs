// Original example from this collection (not a Rosetta Code task): SHA1Vault
// Transliterated from main_py.py.
using System;
using System.Security.Cryptography;
using System.Text;

// XOR each byte of data with the SHA-1 of the key, repeating the 20-byte mask.
static byte[] Sha1Xor(byte[] data, string key)
{
    byte[] mask = SHA1.HashData(Encoding.UTF8.GetBytes(key));
    var result = new byte[data.Length];
    for (int i = 0; i < data.Length; i++) result[i] = (byte)(data[i] ^ mask[i % mask.Length]);
    return result;
}

Console.OutputEncoding = new UTF8Encoding(false);
string text = "Default Secret Message";
string key = "standard-key";
byte[] enc = Sha1Xor(Encoding.UTF8.GetBytes(text), key);
byte[] dec = Sha1Xor(enc, key);
Console.WriteLine("Message:   " + text);
Console.WriteLine("Encrypted: " + Convert.ToHexString(enc).ToLowerInvariant());
Console.WriteLine("Decrypted: " + Encoding.UTF8.GetString(dec));
