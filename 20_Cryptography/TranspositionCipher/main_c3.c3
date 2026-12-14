// Original example from this collection (not a Rosetta Code task): TranspositionCipher
// Transliterated from main_c.c.
import std::io;

fn String encrypt_transposition(int key, String message)
{
    char[256] padded;
    int n = 0;
    foreach (c : message)
    {
        if (c != ' ')
        {
            padded[n] = c;
            n++;
        }
    }
    int rows = (n + key - 1) / key;
    while (n < rows * key)
    {
        padded[n] = 'X';
        n++;
    }
    char[] out = mem::new_array(char, n);
    int k = 0;
    for (int col = 0; col < key; col++)
    {
        for (int row = 0; row < rows; row++)
        {
            out[k] = padded[col + row * key];
            k++;
        }
    }
    return (String)out;
}

fn String decrypt_transposition(int key, String ciphertext)
{
    int n = (int)ciphertext.len;
    int rows = (n + key - 1) / key;
    char[] grid = mem::new_array(char, n);
    int idx = 0;
    for (int col = 0; col < key; col++)
    {
        for (int row = 0; row < rows; row++)
        {
            int index = col + row * key;
            if (idx < n)
            {
                grid[index] = ciphertext[idx];
                idx++;
            }
        }
    }
    return (String)grid;
}

fn void main()
{
    int key = 4;
    String original = "MEETMEATTHEPARK";
    String encrypted = encrypt_transposition(key, original);
    String decrypted = decrypt_transposition(key, encrypted);
    io::printfn("Key:       %d", key);
    io::printfn("Original:  %s", original);
    io::printfn("Encrypted: %s", encrypted);
    io::printfn("Decrypted: %s", decrypted);
}
