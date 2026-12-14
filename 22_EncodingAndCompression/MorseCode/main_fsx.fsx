// Rosetta Code: Morse code - https://rosettacode.org/wiki/Morse_code
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.IO
open System.Text

let elementMs = 50 // element time in ms
let freq = 1280 // tone frequency in Hz
let rate = 44100

let ascii = "!\"$'()+,-./0123456789:;=?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]_"
let codes =
    [| "---."; ".-..-."; "...-..-"; ".----."; "-.--."; "-.--.-"; ".-.-."; "--..--"; "-....-"; ".-.-.-"; "-..-."
       "-----"; ".----"; "..---"; "...--"; "....-"; "....."; "-...."; "--..."; "---.."; "----."
       "---..."; "-.-.-."; "-...-"; "..--.."; ".--.-."
       ".-"; "-..."; "-.-."; "-.."; "."; "..-."; "--."; "...."; ".."; ".---"; "-.-"; ".-.."; "--"
       "-."; "---"; ".--."; "--.-"; ".-."; "..."; "-"; "..-"; "...-"; ".--"; "-..-"; "-.--"; "--.."
       "-.--."; "-.--.-"; "..--.-" |]

let audio = ResizeArray<int16>()

// Integer-only samples (a triangle wave) so every language writes the same bytes.
let generateSegment (frequency: int) (durationMs: int) =
    let count = rate * durationMs / 1000
    for i in 0 .. count - 1 do
        let s =
            if frequency = 0 then 0
            else
                let p = i * frequency % rate
                2 * (if p < 11025 then p elif p < 33075 then 22050 - p else p - rate)
        audio.Add(int16 s)

let message = "The red fox chased the black sheep."
printfn "Message: %s" message
let shown = StringBuilder()
for word in message.Trim().ToUpper().Split(' ') do
    for ch in word do
        let x = ascii.IndexOf ch
        let code = if x < 0 then "?" else codes.[x]
        shown.Append(code).Append(' ') |> ignore
        for element in code do
            generateSegment freq (if element = '-' then 3 * elementMs else elementMs)
            generateSegment 0 elementMs // gap inside a letter (1E)
        generateSegment 0 (2 * elementMs) // gap between letters (3E in all)
    generateSegment 0 (4 * elementMs) // gap between words (7E in all)
    shown.Append("   ") |> ignore
printfn "%s" (shown.ToString())

// RIFF/WAVE, PCM, 16-bit mono
let data = audio.Count * 2
let ms = new MemoryStream()
let bw = new BinaryWriter(ms)
bw.Write(Encoding.ASCII.GetBytes "RIFF")
bw.Write(36 + data)
bw.Write(Encoding.ASCII.GetBytes "WAVEfmt ")
bw.Write 16
bw.Write 1s
bw.Write 1s
bw.Write rate
bw.Write(rate * 2)
bw.Write 2s
bw.Write 16s
bw.Write(Encoding.ASCII.GetBytes "data")
bw.Write data
for s in audio do bw.Write s
let wav = ms.ToArray()
let sum = wav |> Array.sumBy int64
File.WriteAllBytes("morse.wav", wav)
printfn "Wrote morse.wav: %d bytes, checksum %d" wav.Length sum
