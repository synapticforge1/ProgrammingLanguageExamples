// Original example from this collection (not a Rosetta Code task): TranspositionCipher
// Transliterated from main_c.c.
import std.stdio : writeln, writefln;
import std.array : replace;

string encryptTransposition(int key, string message) {
    char[] padded = message.replace(" ", "").dup;
    int rows = (cast(int) padded.length + key - 1) / key;
    while (padded.length < rows * key) padded ~= 'X';
    char[] ciphertext;
    foreach (col; 0 .. key)
        foreach (row; 0 .. rows)
            ciphertext ~= padded[col + row * key];
    return cast(string) ciphertext;
}

string decryptTransposition(int key, string ciphertext) {
    int n = cast(int) ciphertext.length;
    int rows = (n + key - 1) / key;
    char[] grid = new char[n];
    int idx = 0;
    foreach (col; 0 .. key)
        foreach (row; 0 .. rows) {
            int index = col + row * key;
            if (idx < n) {
                grid[index] = ciphertext[idx];
                idx++;
            }
        }
    return cast(string) grid;
}

void main() {
    int key = 4;
    string original = "MEETMEATTHEPARK";
    string encrypted = encryptTransposition(key, original);
    string decrypted = decryptTransposition(key, encrypted);
    writefln("Key:       %d", key);
    writefln("Original:  %s", original);
    writefln("Encrypted: %s", encrypted);
    writefln("Decrypted: %s", decrypted);
}
