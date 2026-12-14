// Original example from this collection (not a Rosetta Code task): SHA1Vault
// Transliterated from main_py.py.
import std.digest.sha : sha1Of;
import std.digest : toHexString, LetterCase;
import std.stdio : writeln, writefln;

// XOR each byte of data with the SHA-1 of the key, repeating the 20-byte mask.
ubyte[] sha1Xor(const(ubyte)[] data, string key)
{
    auto mask = sha1Of(key);
    auto result = new ubyte[data.length];
    foreach (i, b; data)
        result[i] = b ^ mask[i % mask.length];
    return result;
}

void main()
{
    string text = "Default Secret Message";
    string key = "standard-key";
    auto enc = sha1Xor(cast(const(ubyte)[]) text, key);
    auto dec = sha1Xor(enc, key);
    writefln("Message:   %s", text);
    writefln("Encrypted: %s", toHexString!(LetterCase.lower)(enc));
    writefln("Decrypted: %s", cast(string) dec);
}
