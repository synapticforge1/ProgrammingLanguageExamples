// Original example from this collection (not a Rosetta Code task): TranspositionCipher
// Transliterated from main_py.py.
#include <iostream>
#include <string>

std::string encrypt_transposition(int key, const std::string& message) {
    std::string padded;
    for (char c : message) if (c != ' ') padded += c;
    int rows = ((int)padded.size() + key - 1) / key;
    padded.resize(rows * key, 'X');
    std::string ciphertext;
    for (int col = 0; col < key; col++)
        for (int row = 0; row < rows; row++)
            ciphertext += padded[col + row * key];
    return ciphertext;
}

std::string decrypt_transposition(int key, const std::string& ciphertext) {
    int n = (int)ciphertext.size();
    int rows = (n + key - 1) / key;
    std::string grid(n, ' ');
    int idx = 0;
    for (int col = 0; col < key; col++)
        for (int row = 0; row < rows; row++) {
            int index = col + row * key;
            if (idx < n) grid[index] = ciphertext[idx++];
        }
    return grid;
}

int main() {
    int key = 4;
    std::string original = "MEETMEATTHEPARK";
    std::string encrypted = encrypt_transposition(key, original);
    std::string decrypted = decrypt_transposition(key, encrypted);
    std::cout << "Key:       " << key << "\n";
    std::cout << "Original:  " << original << "\n";
    std::cout << "Encrypted: " << encrypted << "\n";
    std::cout << "Decrypted: " << decrypted << "\n";
}
