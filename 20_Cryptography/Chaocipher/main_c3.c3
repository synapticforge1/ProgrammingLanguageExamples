// Rosetta Code: Chaocipher - https://rosettacode.org/wiki/Chaocipher
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module chaocipher;
import std::io;

const String L_ALPHABET = "HXUCZVAMDSLKPEFJRIGTWOBNYQ";
const String R_ALPHABET = "PTLNBQDEOYSFAVZKGJRIHWXUMC";

fn int index_of(char[26]* a, char c)
{
    for (int i = 0; i < 26; i++)
    {
        if ((*a)[i] == c) return i;
    }
    return -1;
}

fn void show_state(char[26]* left, char[26]* right)
{
    io::printfn("%s %s", (String)(*left)[:26], (String)(*right)[:26]);
}

// mode 0 encrypts, mode 1 decrypts; the result is written to out.
fn void chao(String text, char[] out, int mode, bool show)
{
    char[26] left;
    char[26] right;
    char[26] temp;
    for (int i = 0; i < 26; i++)
    {
        left[i] = L_ALPHABET[i];
        right[i] = R_ALPHABET[i];
    }
    if (show)
    {
        io::printn("======================================================");
        io::printn("          left:                     right: ");
        io::printn("======================================================");
        show_state(&left, &right);
        io::printn("");
    }
    foreach (i, c : text)
    {
        int index;
        if (mode == 0)
        {
            index = index_of(&right, c);
            out[i] = left[index];
        }
        else
        {
            index = index_of(&left, c);
            out[i] = right[index];
        }

        // permute left
        for (int j = index; j < 26; ++j) temp[j - index] = left[j];
        for (int j = 0; j < index; ++j) temp[26 - index + j] = left[j];
        char store = temp[1];
        for (int j = 2; j < 14; ++j) temp[j - 1] = temp[j];
        temp[13] = store;
        left = temp;

        // permute right
        for (int j = index; j < 26; ++j) temp[j - index] = right[j];
        for (int j = 0; j < index; ++j) temp[26 - index + j] = right[j];
        store = temp[0];
        for (int j = 1; j < 26; ++j) temp[j - 1] = temp[j];
        temp[25] = store;
        store = temp[2];
        for (int j = 3; j < 14; ++j) temp[j - 1] = temp[j];
        temp[13] = store;
        right = temp;

        if (show) show_state(&left, &right);
    }
}

fn void main()
{
    String plain = "WELLDONEISBETTERTHANWELLSAID";
    char[28] cipher;
    char[28] plain2;
    char[28] scratch;
    io::printfn("L: %s", L_ALPHABET);
    io::printfn("R: %s", R_ALPHABET);
    io::printfn("I: %s", plain);
    chao(plain, &cipher, 0, false);
    io::printfn("O: %s\n", (String)cipher[:28]);
    chao(plain, &scratch, 0, true);
    chao((String)cipher[:28], &plain2, 1, false);
    io::printfn("\nD: %s", (String)plain2[:28]);
}
