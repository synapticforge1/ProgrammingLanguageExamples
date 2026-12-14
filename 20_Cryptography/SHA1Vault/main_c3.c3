// Original example from this collection (not a Rosetta Code task): SHA1Vault
// Transliterated from main_c.c. The SHA-1 is std::hash::sha1.
import std::io, std::hash::sha1;

// XOR each byte of data with the SHA-1 of the key, repeating the 20-byte mask.
fn void sha1_xor(char[] data, String key, char[] out)
{
    char[20] mask = sha1::hash(key);
    foreach (i, b : data)
    {
        out[i] = b ^ mask[i % 20];
    }
}

fn void main()
{
    String text = "Default Secret Message";
    String key = "standard-key";
    char[64] enc;
    char[64] dec;
    usz n = text.len;
    sha1_xor(text, key, enc[:n]);
    sha1_xor(enc[:n], key, dec[:n]);
    io::printfn("Message:   %s", text);
    io::print("Encrypted: ");
    foreach (b : enc[:n])
    {
        io::printf("%02x", b);
    }
    io::printn("");
    io::printfn("Decrypted: %s", (String)dec[:n]);
}
