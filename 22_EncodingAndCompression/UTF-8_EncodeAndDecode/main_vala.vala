// Rosetta Code: UTF-8 encode and decode - https://rosettacode.org/wiki/UTF-8_encode_and_decode
// Transliterated from main_ts.ts (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

// GLib has no Unicode character names.
string name_of (unichar cp) {
    switch (cp) {
    case 0x0041: return "LATIN CAPITAL LETTER A";
    case 0x00F6: return "LATIN SMALL LETTER O WITH DIAERESIS";
    case 0x0416: return "CYRILLIC CAPITAL LETTER ZHE";
    case 0x20AC: return "EURO SIGN";
    case 0x1D11E: return "MUSICAL SYMBOL G CLEF";
    default: return "";
    }
}

string pad_right (string s, int width) {
    // width counts code points
    int len = s.char_count ();
    return len >= width ? s : s + string.nfill (width - len, ' ');
}

void main () {
    unichar[] code_points = { 0x0041, 0x00F6, 0x0416, 0x20AC, 0x1D11E };

    print ("Char  Name                                 Unicode  UTF-8         Decoded\n");
    foreach (unichar cp in code_points) {
        // encode: GLib's unichar.to_string () gives the UTF-8 bytes
        string encoded = cp.to_string ();
        var hex = new StringBuilder ();
        for (int i = 0; i < encoded.length; i++) {
            if (i > 0) hex.append_c (' ');
            hex.append_printf ("%02X", (uint8) encoded.data[i]);
        }
        // decode
        unichar decoded = encoded.get_char (0);
        int n = cp <= 0xFFFF ? 4 : 5;
        int m = decoded <= 0xFFFF ? 12 : 11;
        print ("%s%s  %s  U+%05X  %s  %s\n", encoded, string.nfill (n - 1, ' '),
               pad_right (name_of (cp), 35), (uint) cp, pad_right (hex.str, m), decoded.to_string ());
    }
}
