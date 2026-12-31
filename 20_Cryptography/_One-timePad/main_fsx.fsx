// Rosetta Code: One-time pad - https://rosettacode.org/wiki/One-time_pad
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.IO

let pad = "rsc/pad.1tp" // the task's Wikipedia example pad (never changed)
let copy = "otp_demo.1tp" // temporary working copy, deleted at the end
let message = "SEND MORE MONEY TO THE OLD MILL AT NOON"

// Keep only the letters A-Z (whitespace and the '-' used mark are ignored).
let letters (s: string) =
    String(s.ToUpper().ToCharArray() |> Array.filter (fun c -> c >= 'A' && c <= 'Z'))

// Vigenere-style letter addition: sign +1 encrypts, -1 decrypts.
let shift (text: string) (key: string) (sign: int) =
    String(Array.init text.Length (fun i -> char ((int text.[i] - 65 + sign * (int key.[i] - 65) + 26) % 26 + 65)))

let readLines (path: string) = File.ReadAllText(path).TrimEnd('\n').Split('\n')

let writeLines (path: string) (lines: string[]) = File.WriteAllText(path, String.Join("\n", lines) + "\n")

// Use the next unused pad line: return its index and mark it used with '-'.
let useKey (lines: string[]) =
    let i = lines |> Array.findIndex (fun l -> l.StartsWith " ")
    lines.[i] <- "-" + lines.[i].Substring 1
    i

File.Copy(pad, copy, true)
let lines = readLines copy
let used = lines |> Array.filter (fun l -> l.StartsWith "-") |> Array.length
printfn "Pad copy %s: %d lines, %d used" copy lines.Length used

let plain = letters message
printfn "Message    : %s" message
printfn "Plaintext  : %s" plain

let idx = useKey lines
let key = (letters lines.[idx]).Substring(0, plain.Length)
printfn "Pad line   : %d" (idx + 1)
printfn "Key letters: %s" key
let cipher = shift plain key 1
printfn "Ciphertext : %s" cipher
writeLines copy lines

printfn "Pad copy after encryption:"
for line in readLines copy do
    printfn "%s" (line.TrimEnd())

// The receiver's side: the same pad line, now marked used, decrypts the message.
let lines2 = readLines copy
let key2 = (letters lines2.[idx]).Substring(0, cipher.Length)
printfn "Decrypted  : %s" (shift cipher key2 -1)

File.Delete copy
printfn "Pad copy deleted."
