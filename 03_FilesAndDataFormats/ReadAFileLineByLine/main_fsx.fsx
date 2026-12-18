// Rosetta Code: Read a file line by line - https://rosettacode.org/wiki/Read_a_file_line_by_line
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System.IO

for readLine in File.ReadLines "rsc/input.txt" do
    printfn "%s" (readLine.Trim())
