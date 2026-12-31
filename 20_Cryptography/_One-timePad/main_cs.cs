// Rosetta Code: One-time pad - https://rosettacode.org/wiki/One-time_pad
// Transliterated from main_ts.ts (Rosetta Code's C# section has no standalone program for this task). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.IO;
using System.Linq;
using System.Text;

const string Pad = "rsc/pad.1tp"; // the task's Wikipedia example pad (never changed)
const string Copy = "otp_demo.1tp"; // temporary working copy, deleted at the end
const string Message = "SEND MORE MONEY TO THE OLD MILL AT NOON";

// Keep only the letters A-Z (whitespace and the '-' used mark are ignored).
static string Letters(string s) => new string(s.ToUpper().Where(c => c >= 'A' && c <= 'Z').ToArray());

// Vigenere-style letter addition: sign +1 encrypts, -1 decrypts.
static string Shift(string text, string key, int sign)
{
    var sb = new StringBuilder();
    for (int i = 0; i < text.Length; i++)
        sb.Append((char)((text[i] - 'A' + sign * (key[i] - 'A') + 26) % 26 + 'A'));
    return sb.ToString();
}

static string[] ReadLines(string path) => File.ReadAllText(path).TrimEnd('\n').Split('\n');

static void WriteLines(string path, string[] lines) => File.WriteAllText(path, string.Join("\n", lines) + "\n");

// Use the next unused pad line: return its index and mark it used with '-'.
static int UseKey(string[] lines)
{
    for (int i = 0; i < lines.Length; i++)
        if (lines[i].StartsWith(' '))
        {
            lines[i] = "-" + lines[i].Substring(1);
            return i;
        }
    throw new InvalidOperationException("pad is all used up");
}

File.Copy(Pad, Copy, true);
var lines = ReadLines(Copy);
int used = lines.Count(l => l.StartsWith('-'));
Console.WriteLine($"Pad copy {Copy}: {lines.Length} lines, {used} used");

string plain = Letters(Message);
Console.WriteLine($"Message    : {Message}");
Console.WriteLine($"Plaintext  : {plain}");

int idx = UseKey(lines);
string key = Letters(lines[idx]).Substring(0, plain.Length);
Console.WriteLine($"Pad line   : {idx + 1}");
Console.WriteLine($"Key letters: {key}");
string cipher = Shift(plain, key, 1);
Console.WriteLine($"Ciphertext : {cipher}");
WriteLines(Copy, lines);

Console.WriteLine("Pad copy after encryption:");
foreach (var line in ReadLines(Copy)) Console.WriteLine(line.TrimEnd());

// The receiver's side: the same pad line, now marked used, decrypts the message.
lines = ReadLines(Copy);
key = Letters(lines[idx]).Substring(0, cipher.Length);
Console.WriteLine($"Decrypted  : {Shift(cipher, key, -1)}");

File.Delete(Copy);
Console.WriteLine("Pad copy deleted.");
