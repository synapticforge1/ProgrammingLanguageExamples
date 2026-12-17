// Rosetta Code: Musical scale - https://rosettacode.org/wiki/Musical_scale
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Globalization
open System.IO

let fs = 44100
let noteSamples = 22050 // 500 ms
let fadeLen = 2205 // 50 ms
let names = [| "C4"; "D4"; "E4"; "F4"; "G4"; "A4"; "B4"; "C5" |]
let semitones = [| 0; 2; 4; 5; 7; 9; 11; 12 |]

let dataLen = names.Length * noteSamples * 2
let ms = new MemoryStream()
let bw = new BinaryWriter(ms)
bw.Write("RIFF".ToCharArray()); bw.Write(36 + dataLen)
bw.Write("WAVEfmt ".ToCharArray()); bw.Write(16)
bw.Write(1s); bw.Write(1s) // PCM, mono
bw.Write(fs); bw.Write(fs * 2); bw.Write(2s); bw.Write(16s)
bw.Write("data".ToCharArray()); bw.Write(dataLen)
for k in 0 .. names.Length - 1 do
    let freq = 440.0 * Math.Pow(2.0, float (semitones.[k] - 9) / 12.0)
    Console.WriteLine(names.[k] + " " + freq.ToString("F2", CultureInfo.InvariantCulture))
    for i in 0 .. noteSamples - 1 do
        let mutable s = Math.Sin(freq * (float i / float fs) * 2.0 * Math.PI)
        if i >= noteSamples - fadeLen then
            s <- s * (1.0 - float (i - (noteSamples - fadeLen)) / float (fadeLen - 1))
        bw.Write(int16 (int (s * 32767.0)))
bw.Flush()
let dir = Environment.GetEnvironmentVariable("EXAMPLE_BUILD_DIR")
if not (String.IsNullOrEmpty dir) then File.WriteAllBytes(dir + "/scale.wav", ms.ToArray())
Console.WriteLine("Samples: " + string (names.Length * noteSamples))
Console.WriteLine("WAV bytes: " + string ms.Length)
