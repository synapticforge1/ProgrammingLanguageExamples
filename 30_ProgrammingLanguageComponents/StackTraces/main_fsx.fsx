// Rosetta Code: Stack traces - https://rosettacode.org/wiki/Stack_traces
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Prints the frames of System.Diagnostics.StackTrace with the file reduced to its base name; the frames of F# Interactive's own start-up are left out because they vary by SDK. See ATTRIBUTION.md.
open System
open System.Diagnostics
open System.IO
open System.Runtime.CompilerServices

[<MethodImpl(MethodImplOptions.NoInlining)>]
let inner () =
    for frame in StackTrace(true).GetFrames() do
        let m = frame.GetMethod()
        if m.DeclaringType.Name.StartsWith "FSI_" then
            printfn "at %s.%s() in %s:line %d" m.DeclaringType.Name m.Name (Path.GetFileName(frame.GetFileName())) (frame.GetFileLineNumber())

[<MethodImpl(MethodImplOptions.NoInlining)>]
let middle () = inner (); ()

[<MethodImpl(MethodImplOptions.NoInlining)>]
let outer () = middle (); ()

outer ()
