// Rosetta Code: Bacon cipher - https://rosettacode.org/wiki/Bacon_cipher
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module bacon;
import std::io;

// Maps successively from 'a' to 'z' plus ' ' (index 26) to denote any non-letter.
const String[27] CODES = {
    "AAAAA", "AAAAB", "AAABA", "AAABB", "AABAA",
    "AABAB", "AABBA", "AABBB", "ABAAA", "ABAAB",
    "ABABA", "ABABB", "ABBAA", "ABBAB", "ABBBA",
    "ABBBB", "BAAAA", "BAAAB", "BAABA", "BAABB",
    "BABAA", "BABAB", "BABBA", "BABBB", "BBAAA",
    "BBAAB", "BBBAA"
};

fn String get_code(char c)
{
    if (c >= 'a' && c <= 'z') return CODES[c - 'a'];
    return CODES[26];
}

fn char get_char(String code)
{
    if (code == CODES[26]) return ' ';
    for (int i = 0; i < 26; i++)
    {
        if (CODES[i] == code) return (char)('a' + i);
    }
    return '?';
}

fn char to_lower(char c)
{
    if (c >= 'A' && c <= 'Z') return c + 32;
    return c;
}

fn String bacon_encode(String plain_text, String message)
{
    DString et;
    et.tinit();
    foreach (c : plain_text) et.append(get_code(to_lower(c)));
    String bits = et.str_view();

    // 'A's to be in lower case, 'B's in upper case
    DString mt;
    mt.tinit();
    int count = 0;
    foreach (ch : message)
    {
        char c = to_lower(ch);
        if (c >= 'a' && c <= 'z')
        {
            if (bits[count] == 'A')
            {
                mt.append(c);
            }
            else
            {
                mt.append((char)(c - 32)); // upper case equivalent
            }
            count++;
            if (count == bits.len) break;
        }
        else
        {
            mt.append(c);
        }
    }
    return mt.str_view();
}

fn String bacon_decode(String cipher_text)
{
    DString ct;
    ct.tinit();
    foreach (c : cipher_text)
    {
        if (c >= 'a' && c <= 'z')
        {
            ct.append('A');
        }
        else if (c >= 'A' && c <= 'Z')
        {
            ct.append('B');
        }
    }
    String bits = ct.str_view();

    DString pt;
    pt.tinit();
    for (usz i = 0; i + 5 <= bits.len; i += 5)
    {
        pt.append(get_char(bits[i:5]));
    }
    return pt.str_view();
}

fn void main()
{
    String plain_text = "the quick brown fox jumps over the lazy dog";
    String message = "bacon's cipher is a method of steganography created by francis bacon. "
        "this task is to implement a program for encryption and decryption of "
        "plaintext using the simple alphabet of the baconian cipher or some "
        "other kind of representation of this alphabet (make anything signify anything). "
        "the baconian alphabet may optionally be extended to encode all lower "
        "case characters individually and/or adding a few punctuation characters "
        "such as the space.";
    String cipher_text = bacon_encode(plain_text, message);
    io::printfn("Cipher text ->\n%s", cipher_text);
    String hidden_text = bacon_decode(cipher_text);
    io::printfn("\nHidden text ->\n%s", hidden_text);
}
