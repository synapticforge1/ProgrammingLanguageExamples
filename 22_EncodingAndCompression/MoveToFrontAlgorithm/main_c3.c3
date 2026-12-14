// Rosetta Code: Move-to-front algorithm - https://rosettacode.org/wiki/Move-to-front_algorithm
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn int move_to_front(char[] table, char c)
{
    int shift = 0;
    while (table[shift] != c) shift++;
    for (int j = shift; j > 0; j--) table[j] = table[j - 1];
    table[0] = c;
    return shift;
}

fn void encode(String sym, int[] pass)
{
    char[26] table = "abcdefghijklmnopqrstuvwxyz";
    foreach (i, c : sym)
    {
        pass[i] = move_to_front(&table, c);
    }
}

fn void decode(int[] pass, char[] sym)
{
    char[26] table = "abcdefghijklmnopqrstuvwxyz";
    foreach (i, p : pass)
    {
        char c = table[p];
        move_to_front(&table, c);
        sym[i] = c;
    }
}

fn void main()
{
    String[3] words = { "broood", "bananaaa", "hiphophiphop" };
    foreach (s : words)
    {
        int[32] pass;
        char[32] back;
        int len = (int)s.len;
        encode(s, pass[:len]);
        decode(pass[:len], back[:len]);
        for (int k = 0; k < 12 - len; k++) io::print(" ");
        io::printf("'%s' encodes to [", s);
        for (int j = 0; j < len; j++)
        {
            if (j > 0) io::print(", ");
            io::printf("%d", pass[j]);
        }
        io::printfn("], decodes back to '%s'", (String)back[:len]);
        assert((String)back[:len] == s, "Whoops!");
    }
}
