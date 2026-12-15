// Rosetta Code: Tokenize a string with escaping - https://rosettacode.org/wiki/Tokenize_a_string_with_escaping
// Transliterated from main_rs.rs (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::collections::list;

const char SEPARATOR = '|';
const char ESCAPE = '^';
const String STRING = "one^|uno||three^^^^|four^^^|^cuatro|";

fn List{String} tokenize(String s)
{
    List{String} tokens;
    tokens.tinit();
    DString token;
    token.tinit();
    usz i = 0;
    while (i < s.len)
    {
        char ch = s[i];
        i++;
        if (ch == SEPARATOR)
        {
            tokens.push(token.copy_str(mem));
            token.clear();
        }
        else if (ch == ESCAPE)
        {
            if (i < s.len)
            {
                token.append_char(s[i]);
                i++;
            }
        }
        else
        {
            token.append_char(ch);
        }
    }
    tokens.push(token.copy_str(mem));
    return tokens;
}

fn void main()
{
    List{String} tokens = tokenize(STRING);
    io::print("[");
    foreach (i, t : tokens)
    {
        if (i > 0) io::print(", ");
        io::printf("'%s'", t);
    }
    io::printn("]");
}
