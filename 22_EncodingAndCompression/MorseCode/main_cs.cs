// Rosetta Code: Morse code - https://rosettacode.org/wiki/Morse_code
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data: it keeps the Dictionary of codes and the loop over the characters and symbols, but writes morse.wav (D32) instead of calling Console.Beep. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.IO;
using System.Text;

const int ElementMs = 50;   // element time in ms
const int Freq = 1280;      // tone frequency in Hz
const int Rate = 44100;

string ascii = "!\"$'()+,-./0123456789:;=?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]_";
string[] morse = {
    "---.", ".-..-.", "...-..-", ".----.", "-.--.", "-.--.-", ".-.-.", "--..--", "-....-", ".-.-.-", "-..-.",
    "-----", ".----", "..---", "...--", "....-", ".....", "-....", "--...", "---..", "----.",
    "---...", "-.-.-.", "-...-", "..--..", ".--.-.",
    ".-", "-...", "-.-.", "-..", ".", "..-.", "--.", "....", "..", ".---", "-.-", ".-..", "--",
    "-.", "---", ".--.", "--.-", ".-.", "...", "-", "..-", "...-", ".--", "-..-", "-.--", "--..",
    "-.--.", "-.--.-", "..--.-"
};
Dictionary<char, string> Codes = new Dictionary<char, string>();
for (int i = 0; i < ascii.Length; i++) Codes[ascii[i]] = morse[i];

var audio = new List<short>();

// Integer-only samples (a triangle wave) so every language writes the same bytes.
void Segment(int freq, int durationMs)
{
    int count = Rate * durationMs / 1000;
    for (int i = 0; i < count; i++)
    {
        int s = 0;
        if (freq != 0)
        {
            int p = i * freq % Rate;
            s = 2 * (p < 11025 ? p : p < 33075 ? 22050 - p : p - Rate);
        }
        audio.Add((short)s);
    }
}

string message = "The red fox chased the black sheep.";
Console.WriteLine($"Message: {message}");
var shown = new StringBuilder();
foreach (string word in message.Trim().ToUpper().Split(' '))
{
    foreach (char c in word)
    {
        string rslt = Codes.TryGetValue(c, out var code) ? code : "?";
        shown.Append(rslt).Append(' ');
        foreach (char c2 in rslt)
        {
            Segment(Freq, c2 == '-' ? 3 * ElementMs : ElementMs);
            Segment(0, ElementMs);          // gap inside a letter (1E)
        }
        Segment(0, 2 * ElementMs);          // gap between letters (3E in all)
    }
    Segment(0, 4 * ElementMs);              // gap between words (7E in all)
    shown.Append("   ");
}
Console.WriteLine(shown.ToString());

// RIFF/WAVE, PCM, 16-bit mono
var ms = new MemoryStream();
var bw = new BinaryWriter(ms);
int data = audio.Count * 2;
bw.Write(Encoding.ASCII.GetBytes("RIFF")); bw.Write(36 + data); bw.Write(Encoding.ASCII.GetBytes("WAVEfmt "));
bw.Write(16); bw.Write((short)1); bw.Write((short)1); bw.Write(Rate); bw.Write(Rate * 2); bw.Write((short)2); bw.Write((short)16);
bw.Write(Encoding.ASCII.GetBytes("data")); bw.Write(data);
foreach (short s in audio) bw.Write(s);
byte[] wav = ms.ToArray();
long sum = 0;
foreach (byte b in wav) sum += b;
File.WriteAllBytes("morse.wav", wav);
Console.WriteLine($"Wrote morse.wav: {wav.Length} bytes, checksum {sum}");
