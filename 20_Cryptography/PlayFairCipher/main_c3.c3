// Rosetta Code: Playfair cipher - https://rosettacode.org/wiki/Playfair_cipher
// Transliterated from main_go.go (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

enum PlayfairOption { NO_Q, I_EQUALS_J }

struct Playfair
{
    PlayfairOption pfo;
    char[5][5] table;
}

fn void Playfair.init(&self, String keyword, PlayfairOption pfo)
{
    self.pfo = pfo;
    // Build table.
    bool[26] used;
    if (pfo == NO_Q)
    {
        used[16] = true; // Q used
    }
    else
    {
        used[9] = true; // J used
    }
    int n = 0; // cells filled
    // The keyword comes first, then the alphabet.
    String alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
    for (int k = 0; n < 25; k++)
    {
        char raw = k < keyword.len ? keyword[k] : alphabet[k - (int)keyword.len];
        char c = raw >= 'a' && raw <= 'z' ? raw - 32 : raw;
        if (c < 'A' || c > 'Z') continue;
        int d = c - 'A';
        if (!used[d])
        {
            self.table[n / 5][n % 5] = c;
            used[d] = true;
            n++;
        }
    }
}

// Writes the clean text into out and returns its length.
fn int Playfair.clean_text(&self, String plain, char[] out)
{
    int len = 0;
    char prev = 0;
    foreach (raw : plain)
    {
        char next = raw >= 'a' && raw <= 'z' ? raw - 32 : raw;
        if (next < 'A' || next > 'Z' || (next == 'Q' && self.pfo == NO_Q)) continue;
        if (next == 'J' && self.pfo == I_EQUALS_J) next = 'I';
        if (next == prev)
        {
            out[len++] = 'X';
        }
        out[len++] = next;
        prev = next;
    }
    if (len % 2 == 1)
    {
        // Dangling letter at end so add another letter to complete digram.
        out[len] = out[len - 1] != 'X' ? 'X' : 'Z';
        len++;
    }
    return len;
}

fn void Playfair.find_char(&self, char c, int* row, int* col)
{
    for (int i = 0; i < 5; i++)
    {
        for (int j = 0; j < 5; j++)
        {
            if (self.table[i][j] == c)
            {
                *row = i;
                *col = j;
                return;
            }
        }
    }
    *row = -1;
    *col = -1;
}

fn int Playfair.encode(&self, String plain, char[] out)
{
    char[256] clean;
    int l = self.clean_text(plain, &clean);
    int n = 0;
    for (int i = 0; i < l; i += 2)
    {
        int row1, col1, row2, col2;
        self.find_char(clean[i], &row1, &col1);
        self.find_char(clean[i + 1], &row2, &col2);
        if (row1 == row2)
        {
            out[n] = self.table[row1][(col1 + 1) % 5];
            out[n + 1] = self.table[row2][(col2 + 1) % 5];
        }
        else if (col1 == col2)
        {
            out[n] = self.table[(row1 + 1) % 5][col1];
            out[n + 1] = self.table[(row2 + 1) % 5][col2];
        }
        else
        {
            out[n] = self.table[row1][col2];
            out[n + 1] = self.table[row2][col1];
        }
        n += 2;
        if (i < l - 2)
        {
            out[n++] = ' ';
        }
    }
    return n;
}

fn int Playfair.decode(&self, String cipher, char[] out)
{
    int n = 0;
    int l = (int)cipher.len;
    // cipher includes spaces so we step over them.
    for (int i = 0; i < l; i += 3)
    {
        int row1, col1, row2, col2;
        self.find_char(cipher[i], &row1, &col1);
        self.find_char(cipher[i + 1], &row2, &col2);
        if (row1 == row2)
        {
            out[n] = self.table[row1][(col1 + 4) % 5];
            out[n + 1] = self.table[row2][(col2 + 4) % 5];
        }
        else if (col1 == col2)
        {
            out[n] = self.table[(row1 + 4) % 5][col1];
            out[n + 1] = self.table[(row2 + 4) % 5][col2];
        }
        else
        {
            out[n] = self.table[row1][col2];
            out[n + 1] = self.table[row2][col1];
        }
        n += 2;
        if (i < l - 3)
        {
            out[n++] = ' ';
        }
    }
    return n;
}

fn void Playfair.print_table(&self)
{
    io::printn("The table to be used is :\n");
    for (int i = 0; i < 5; i++)
    {
        for (int j = 0; j < 5; j++)
        {
            if (j > 0) io::print(" ");
            io::printf("%c", self.table[i][j]);
        }
        io::printn("");
    }
}

fn void main()
{
    // Fixed input (the task's example); J = I.
    Playfair pf;
    pf.init("Playfair example", I_EQUALS_J);
    pf.print_table();
    char[512] enc_buf;
    char[512] dec_buf;
    int en = pf.encode("Hide the gold in...the TREESTUMP!!!", &enc_buf);
    String encoded = (String)enc_buf[:en];
    io::printfn("\nEncoded text is : %s", encoded);
    int dn = pf.decode(encoded, &dec_buf);
    io::printfn("Decoded text is : %s", (String)dec_buf[:dn]);
}
