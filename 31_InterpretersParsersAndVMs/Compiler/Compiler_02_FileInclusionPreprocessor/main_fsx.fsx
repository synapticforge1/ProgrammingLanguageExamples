// Rosetta Code: Compiler/Simple file inclusion pre processor - https://rosettacode.org/wiki/Compiler/Simple_file_inclusion_pre_processor
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Syntax: include("file") with whitespace on both sides; one pass, no nested includes. Reads argv[1] or rsc/input.txt.
open System
open System.IO
open System.Text.RegularExpressions

let infile = if fsi.CommandLineArgs.Length > 1 then fsi.CommandLineArgs.[1] else "rsc/input.txt"

let includefile (m: Match) : string =
    try
        m.Groups.[1].Value + File.ReadAllText m.Groups.[2].Value + m.Groups.[3].Value
    with y ->
        eprintfn "Warning: %s" y.Message
        m.Value

let input = File.ReadAllText infile
let output = Regex.Replace(input, "(\\s)include\\(\"([^\"]+)\"\\)(\\s)", MatchEvaluator includefile)
stdout.Write output
stdout.Flush()
