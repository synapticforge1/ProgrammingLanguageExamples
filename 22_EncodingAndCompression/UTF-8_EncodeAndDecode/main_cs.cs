// Rosetta Code: UTF-8 encode and decode - https://rosettacode.org/wiki/UTF-8_encode_and_decode
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;
using System.Text;

static byte[] MyEncoder(int codepoint) => Encoding.UTF8.GetBytes(char.ConvertFromUtf32(codepoint));
static string MyDecoder(byte[] utf8bytes) => Encoding.UTF8.GetString(utf8bytes);

// .NET has no Unicode character names, so the five names are listed here.
var names = new System.Collections.Generic.Dictionary<int, string> {
    [0x0041] = "LATIN CAPITAL LETTER A",
    [0x00F6] = "LATIN SMALL LETTER O WITH DIAERESIS",
    [0x0416] = "CYRILLIC CAPITAL LETTER ZHE",
    [0x20AC] = "EURO SIGN",
    [0x1D11E] = "MUSICAL SYMBOL G CLEF",
};

// write UTF-8 without a byte order mark, whatever the console code page is
var stdout = Console.OpenStandardOutput();
void Print(string s) { var b = new UTF8Encoding(false).GetBytes(s + "\n"); stdout.Write(b, 0, b.Length); }

Print("Char  Name                                 Unicode  UTF-8         Decoded");
foreach (int unicodePoint in new int[] { 0x0041, 0x00F6, 0x0416, 0x20AC, 0x1D11E })
{
    byte[] asUtf8bytes = MyEncoder(unicodePoint);
    string theCharacter = MyDecoder(asUtf8bytes);
    string hex = BitConverter.ToString(asUtf8bytes).Replace('-', ' ');
    int decoded = char.ConvertToUtf32(theCharacter, 0);
    int n = unicodePoint <= 0xFFFF ? 4 : 5;
    int m = decoded <= 0xFFFF ? 12 : 11;
    Print(char.ConvertFromUtf32(unicodePoint) + new string(' ', n - 1) + "  " + names[unicodePoint].PadRight(35)
        + "  U+" + unicodePoint.ToString("X5") + "  " + hex.PadRight(m) + "  " + theCharacter);
}
