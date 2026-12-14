// Original example from this collection (not a Rosetta Code task): TranspositionCipher
// Transliterated from main_py.py.
static string EncryptTransposition(int key, string message)
{
    var padded = new System.Text.StringBuilder(message.Replace(" ", ""));
    int rows = (padded.Length + key - 1) / key;
    while (padded.Length < rows * key) padded.Append('X');
    var ciphertext = new System.Text.StringBuilder();
    for (int col = 0; col < key; col++)
        for (int row = 0; row < rows; row++)
            ciphertext.Append(padded[col + row * key]);
    return ciphertext.ToString();
}

static string DecryptTransposition(int key, string ciphertext)
{
    int rows = (ciphertext.Length + key - 1) / key;
    var grid = new char[ciphertext.Length];
    int idx = 0;
    for (int col = 0; col < key; col++)
        for (int row = 0; row < rows; row++)
        {
            int index = col + row * key;
            if (idx < ciphertext.Length) grid[index] = ciphertext[idx++];
        }
    return new string(grid);
}

int key = 4;
string original = "MEETMEATTHEPARK";
string encrypted = EncryptTransposition(key, original);
string decrypted = DecryptTransposition(key, encrypted);
Console.WriteLine($"Key:       {key}");
Console.WriteLine($"Original:  {original}");
Console.WriteLine($"Encrypted: {encrypted}");
Console.WriteLine($"Decrypted: {decrypted}");
