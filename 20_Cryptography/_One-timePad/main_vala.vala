// Rosetta Code: One-time pad - https://rosettacode.org/wiki/One-time_pad
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const string PAD = "rsc/pad.1tp";          // the task's Wikipedia example pad (never changed)
const string COPY = "otp_demo.1tp";    // temporary working copy, deleted at the end
const string MESSAGE = "SEND MORE MONEY TO THE OLD MILL AT NOON";

// Keep only the letters A-Z (whitespace and the '-' used mark are ignored).
string letters (string s) {
    var sb = new StringBuilder ();
    foreach (char c in s.up ().to_utf8 ()) {
        if (c >= 'A' && c <= 'Z') sb.append_c (c);
    }
    return sb.str;
}

// Vigenere-style letter addition: sign +1 encrypts, -1 decrypts.
string shift (string text, string key, int sign) {
    var sb = new StringBuilder ();
    for (int i = 0; i < text.length; i++) {
        int v = (((text[i] - 'A') + sign * (key[i] - 'A')) % 26 + 26) % 26;
        sb.append_c ((char) (v + 'A'));
    }
    return sb.str;
}

string[] read_lines (string name) throws Error {
    string content;
    FileUtils.get_contents (name, out content);
    string[] parts = content.split ("\n");
    return parts[0:parts.length - 1]; // drop the text after the final newline
}

void write_lines (string name, string[] lines) throws Error {
    var sb = new StringBuilder ();
    foreach (string l in lines) {
        sb.append (l);
        sb.append_c ('\n');
    }
    FileUtils.set_contents (name, sb.str);
}

void main () {
    try {
        string data;
        FileUtils.get_contents (PAD, out data);
        FileUtils.set_contents (COPY, data);
        string[] lines = read_lines (COPY);
        int used = 0;
        foreach (string l in lines) {
            if (l.has_prefix ("-")) used++;
        }
        print ("Pad copy %s: %d lines, %d used\n", COPY, lines.length, used);

        string plain = letters (MESSAGE);
        print ("Message    : %s\n", MESSAGE);
        print ("Plaintext  : %s\n", plain);

        // Use the next unused pad line: find its index and mark it used with '-'.
        int idx = 0;
        for (int i = 0; i < lines.length; i++) {
            if (lines[i].has_prefix (" ")) {
                idx = i;
                break;
            }
        }
        string key = letters (lines[idx]).substring (0, plain.length);
        lines[idx] = "-" + lines[idx].substring (1);
        print ("Pad line   : %d\n", idx + 1);
        print ("Key letters: %s\n", key);
        string cipher = shift (plain, key, 1);
        print ("Ciphertext : %s\n", cipher);
        write_lines (COPY, lines);

        print ("Pad copy after encryption:\n");
        foreach (string l in read_lines (COPY)) {
            print ("%s\n", l.chomp ());
        }

        // The receiver's side: the same pad line, now marked used, decrypts the message.
        lines = read_lines (COPY);
        key = letters (lines[idx]).substring (0, cipher.length);
        print ("Decrypted  : %s\n", shift (cipher, key, -1));

        FileUtils.remove (COPY);
        print ("Pad copy deleted.\n");
    } catch (Error e) {
        stderr.printf ("error: %s\n", e.message);
    }
}
