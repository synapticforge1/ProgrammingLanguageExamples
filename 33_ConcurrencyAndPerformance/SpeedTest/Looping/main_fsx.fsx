// Original benchmark from this collection (not a Rosetta Code task): Looping
// Transliterated from main_cs.cs.
open System
open System.Diagnostics
open System.Text

let runner () : string =
    // A pre-sized StringBuilder avoids repeated concatenation.
    let sb = StringBuilder(8000000)
    for i in 1 .. 1000000 do
        sb.Append(i).Append(' ') |> ignore
    sb.ToString()

let watch = Stopwatch.StartNew()
let output = runner ()
watch.Stop()

// The string itself is not printed (about 6.9 MB); a summary read back from it is.
let mutable count = 0
for c in output do
    if c = ' ' then count <- count + 1
let last = output.LastIndexOf(' ', output.Length - 2) + 1
Console.WriteLine($"Built a string of {count} numbers: {output.Length} characters")
Console.WriteLine($"Last number: {output.Substring(last, output.Length - 1 - last)}")

Console.Error.WriteLine($"{watch.Elapsed.TotalMilliseconds} milli-s")
