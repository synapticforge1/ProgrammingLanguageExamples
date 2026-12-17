// Rosetta Code: Musical scale - https://rosettacode.org/wiki/Musical_scale
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Globalization;
using System.IO;

const int fs = 44100;
const int noteSamples = 22050; // 500 ms
const int fadeLen = 2205; // 50 ms
string[] names = { "C4", "D4", "E4", "F4", "G4", "A4", "B4", "C5" };
int[] semitones = { 0, 2, 4, 5, 7, 9, 11, 12 };

int dataLen = names.Length * noteSamples * 2;
var ms = new MemoryStream();
var bw = new BinaryWriter(ms);
bw.Write("RIFF".ToCharArray()); bw.Write(36 + dataLen);
bw.Write("WAVEfmt ".ToCharArray()); bw.Write(16);
bw.Write((short)1); bw.Write((short)1); // PCM, mono
bw.Write(fs); bw.Write(fs * 2); bw.Write((short)2); bw.Write((short)16);
bw.Write("data".ToCharArray()); bw.Write(dataLen);
for (int k = 0; k < names.Length; k++)
{
    double freq = 440.0 * Math.Pow(2.0, (semitones[k] - 9) / 12.0);
    Console.WriteLine(names[k] + " " + freq.ToString("F2", CultureInfo.InvariantCulture));
    for (int i = 0; i < noteSamples; i++)
    {
        double s = Math.Sin(freq * ((double)i / fs) * 2 * Math.PI);
        if (i >= noteSamples - fadeLen) s *= 1.0 - (double)(i - (noteSamples - fadeLen)) / (fadeLen - 1);
        bw.Write((short)(int)(s * 32767));
    }
}
bw.Flush();
var dir = Environment.GetEnvironmentVariable("EXAMPLE_BUILD_DIR");
if (!string.IsNullOrEmpty(dir)) File.WriteAllBytes(dir + "/scale.wav", ms.ToArray());
Console.WriteLine("Samples: " + names.Length * noteSamples);
Console.WriteLine("WAV bytes: " + ms.Length);
