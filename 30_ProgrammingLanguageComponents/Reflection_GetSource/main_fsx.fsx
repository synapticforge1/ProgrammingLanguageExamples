// Rosetta Code: Reflection/Get source - https://rosettacode.org/wiki/Reflection/Get_source
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System.Diagnostics
open System.IO

let someFunc () =
    let frame = StackTrace(true).GetFrame(0)
    printfn "Method      = %s" (frame.GetMethod().Name)
    printfn "File        = %s" (Path.GetFileName(frame.GetFileName()))
    printfn "Line:column = %d:%d" (frame.GetFileLineNumber()) (frame.GetFileColumnNumber())

someFunc ()
