// Rosetta Code: Strip a set of characters from a string - https://rosettacode.org/wiki/Strip_a_set_of_characters_from_a_string
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module main;
import std::io;

fn String strip_chars(String string, String chars)
{
    char[] newstr = mem::new_array(char, string.len);
    usz counter = 0;
    foreach (ch : string)
    {
        bool found = false;
        foreach (c : chars)
        {
            if (c == ch)
            {
                found = true;
                break;
            }
        }
        if (!found)
        {
            newstr[counter] = ch;
            counter++;
        }
    }
    return (String)newstr[:counter];
}

fn void main()
{
    String s = strip_chars("She was a soul stripper. She took my heart!", "aei");
    io::printn(s);
}
