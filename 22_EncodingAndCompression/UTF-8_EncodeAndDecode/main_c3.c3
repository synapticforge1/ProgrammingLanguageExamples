// Rosetta Code: UTF-8 encode and decode - https://rosettacode.org/wiki/UTF-8_encode_and_decode
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

// Encode one code point as 1 to 4 UTF-8 bytes; returns the byte count.
fn int to_utf8(uint cp, char[4]* out)
{
    if (cp < 0x80)
    {
        (*out)[0] = (char)cp;
        return 1;
    }
    if (cp < 0x800)
    {
        (*out)[0] = (char)(0xC0 | (cp >> 6));
        (*out)[1] = (char)(0x80 | (cp & 0x3F));
        return 2;
    }
    if (cp < 0x10000)
    {
        (*out)[0] = (char)(0xE0 | (cp >> 12));
        (*out)[1] = (char)(0x80 | ((cp >> 6) & 0x3F));
        (*out)[2] = (char)(0x80 | (cp & 0x3F));
        return 3;
    }
    (*out)[0] = (char)(0xF0 | (cp >> 18));
    (*out)[1] = (char)(0x80 | ((cp >> 12) & 0x3F));
    (*out)[2] = (char)(0x80 | ((cp >> 6) & 0x3F));
    (*out)[3] = (char)(0x80 | (cp & 0x3F));
    return 4;
}

// Decode the UTF-8 bytes of one character back to its code point.
fn uint to_cp(char[4]* b)
{
    uint b0 = (*b)[0];
    if (b0 < 0x80) return b0;
    if (b0 < 0xE0) return ((b0 & 0x1F) << 6) | ((*b)[1] & 0x3F);
    if (b0 < 0xF0) return ((b0 & 0x0F) << 12) | (((uint)(*b)[1] & 0x3F) << 6) | ((*b)[2] & 0x3F);
    return ((b0 & 0x07) << 18) | (((uint)(*b)[1] & 0x3F) << 12) | (((uint)(*b)[2] & 0x3F) << 6) | ((*b)[3] & 0x3F);
}

// C3's standard library has no Unicode character names.
fn String name_of(uint cp)
{
    switch (cp)
    {
        case 0x0041: return "LATIN CAPITAL LETTER A";
        case 0x00F6: return "LATIN SMALL LETTER O WITH DIAERESIS";
        case 0x0416: return "CYRILLIC CAPITAL LETTER ZHE";
        case 0x20AC: return "EURO SIGN";
        case 0x1D11E: return "MUSICAL SYMBOL G CLEF";
        default: return "";
    }
}

fn void spaces(int count)
{
    for (int i = 0; i < count; i++) io::print(" ");
}

fn void main()
{
    uint[5] input = { 0x0041, 0x00F6, 0x0416, 0x20AC, 0x1D11E };
    io::printn("Char  Name                                 Unicode  UTF-8         Decoded");
    foreach (cp : input)
    {
        char[4] bytes;
        int len = to_utf8(cp, &bytes);
        uint decoded = to_cp(&bytes);
        char[4] again;
        int alen = to_utf8(decoded, &again);

        io::printf("%s", (String)bytes[:len]);
        spaces((cp <= 0xFFFF ? 4 : 5) - 1);
        String name = name_of(cp);
        io::printf("  %s", name);
        spaces(35 - (int)name.len);
        io::printf("  U+%05X  ", cp);
        int hexlen = 0;
        for (int i = 0; i < len; i++)
        {
            if (i > 0)
            {
                io::print(" ");
                hexlen++;
            }
            io::printf("%02X", bytes[i]);
            hexlen += 2;
        }
        spaces((decoded <= 0xFFFF ? 12 : 11) - hexlen);
        io::printf("  %s\n", (String)again[:alen]);
    }
}
