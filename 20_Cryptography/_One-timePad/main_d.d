// Rosetta Code: One-time pad - https://rosettacode.org/wiki/One-time_pad
// Transliterated from main_ts.ts (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;
import std.file : copy, readText, remove, write;
import std.string : chomp, splitLines, stripRight, toUpper;
import std.algorithm : count, startsWith;
import std.array : join;

enum PAD = "rsc/pad.1tp"; // the task's Wikipedia example pad (never changed)
enum COPY = "otp_demo.1tp"; // temporary working copy, deleted at the end
enum MESSAGE = "SEND MORE MONEY TO THE OLD MILL AT NOON";

// Keep only the letters A-Z (whitespace and the '-' used mark are ignored).
string letters(string s)
{
    char[] o;
    foreach (c; s.toUpper())
        if (c >= 'A' && c <= 'Z')
            o ~= cast(char) c;
    return o.idup;
}

// Vigenere-style letter addition: sign +1 encrypts, -1 decrypts.
string shift(string text, string key, int sign)
{
    char[] o;
    foreach (i, c; text)
        o ~= cast(char)(((c - 65 + sign * (key[i] - 65)) % 26 + 26) % 26 + 65);
    return o.idup;
}

string[] readLines(string path)
{
    return readText(path).chomp().splitLines();
}

void writeLines(string path, string[] lines)
{
    write(path, lines.join("\n") ~ "\n");
}

void main()
{
    copy(PAD, COPY);
    auto lines = readLines(COPY);
    auto used = lines.count!(l => l.startsWith("-"));
    writefln("Pad copy %s: %d lines, %d used", COPY, lines.length, used);

    string plain = letters(MESSAGE);
    writefln("Message    : %s", MESSAGE);
    writefln("Plaintext  : %s", plain);

    // Use the next unused pad line: find its index and mark it used with '-'.
    size_t idx = 0;
    foreach (i, l; lines)
        if (l.startsWith(" "))
        {
            idx = i;
            break;
        }
    string key = letters(lines[idx])[0 .. plain.length];
    lines[idx] = "-" ~ lines[idx][1 .. $];
    writefln("Pad line   : %d", idx + 1);
    writefln("Key letters: %s", key);
    string cipher = shift(plain, key, 1);
    writefln("Ciphertext : %s", cipher);
    writeLines(COPY, lines);

    writeln("Pad copy after encryption:");
    foreach (l; readLines(COPY))
        writeln(l.stripRight());

    // The receiver's side: the same pad line, now marked used, decrypts the message.
    lines = readLines(COPY);
    key = letters(lines[idx])[0 .. cipher.length];
    writefln("Decrypted  : %s", shift(cipher, key, -1));

    remove(COPY);
    writeln("Pad copy deleted.");
}
