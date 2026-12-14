// Original example from this collection (not a Rosetta Code task): TranspositionCipher
// Transliterated from main_py.py.
string encrypt_transposition(int key, string message) {
    var sb = new StringBuilder();
    for (int i = 0; i < message.length; i++) {
        if (message[i] != ' ') sb.append_c(message[i]);
    }
    int rows = (sb.str.length + key - 1) / key;
    while (sb.str.length < rows * key) sb.append_c('X');
    string padded = sb.str;
    var ct = new StringBuilder();
    for (int col = 0; col < key; col++) {
        for (int row = 0; row < rows; row++) {
            ct.append_c(padded[col + row * key]);
        }
    }
    return ct.str;
}

string decrypt_transposition(int key, string ciphertext) {
    int n = ciphertext.length;
    int rows = (n + key - 1) / key;
    char[] grid = new char[n];
    int idx = 0;
    for (int col = 0; col < key; col++) {
        for (int row = 0; row < rows; row++) {
            int index = col + row * key;
            if (idx < n) {
                grid[index] = (char) ciphertext[idx];
                idx++;
            }
        }
    }
    var sb = new StringBuilder();
    for (int i = 0; i < n; i++) sb.append_c(grid[i]);
    return sb.str;
}

void main() {
    int key = 4;
    string original = "MEETMEATTHEPARK";
    string encrypted = encrypt_transposition(key, original);
    string decrypted = decrypt_transposition(key, encrypted);
    print("Key:       %d\n", key);
    print("Original:  %s\n", original);
    print("Encrypted: %s\n", encrypted);
    print("Decrypted: %s\n", decrypted);
}
