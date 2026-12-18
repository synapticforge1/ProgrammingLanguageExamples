// Rosetta Code: Read a specific line from a file - https://rosettacode.org/wiki/Read_a_specific_line_from_a_file
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System.IO

if not (File.Exists "rsc/input.txt") then
    printfn "File 'input.txt' not found."
else
    let lines = File.ReadAllLines "rsc/input.txt"
    if lines.Length < 7 then
        printfn "There are only %d lines in the file" lines.Length
    else
        let line7 = lines.[6].Trim()
        if line7 = "" then
            printfn "The seventh line is empty"
        else
            printfn "The seventh line is : %s" line7
