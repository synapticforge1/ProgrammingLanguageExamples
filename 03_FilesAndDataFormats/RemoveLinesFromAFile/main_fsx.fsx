// Rosetta Code: Remove lines from a file - https://rosettacode.org/wiki/Remove_lines_from_a_file
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in a fresh work_fsx/ folder (D82): copies rsc/input_original.txt there, removes 3 lines from line 2, prints before and after, cleans up. Retries removal (Windows can briefly hold a deleted file).
open System
open System.IO

Console.OutputEncoding <- Text.UTF8Encoding(false)

// Windows can briefly hold a deleted file: retry the removal up to 50 times, 20 ms apart.
let removeWork () =
    let mutable i = 0
    while i < 50 && Directory.Exists "work_fsx" do
        try Directory.Delete("work_fsx", true) with _ -> ()
        if Directory.Exists "work_fsx" then Threading.Thread.Sleep 20
        i <- i + 1
    if Directory.Exists "work_fsx" then failwith "cannot remove work_fsx"

let removeLines (fileName: string) (startLine: int) (numLines: int) =
    if not (File.Exists fileName) then
        printfn "%s does not exist" (Path.GetFileName fileName)
    else
        let text = File.ReadAllText fileName
        let lines = text.Split('\n') |> Array.toList
        // a final newline leaves an empty last piece: it is not a line
        let lines = if text.EndsWith "\n" then List.take (lines.Length - 1) lines else lines
        let size = lines.Length
        if startLine > size then
            printfn "The starting line is beyond the length of the file"
        else
            let mutable n = numLines
            if startLine + numLines - 1 > size then
                printfn "Attempting to remove some lines which are beyond the end of the file"
                n <- size - startLine + 1
            let kept = List.take (startLine - 1) lines @ List.skip (startLine + n - 1) lines
            let tail = if text.EndsWith "\n" then "\n" else ""
            File.WriteAllText(fileName, String.Join("\n", kept) + tail)

let printFile (fileName: string) (message: string) =
    if not (File.Exists fileName) then
        printfn "%s does not exist" (Path.GetFileName fileName)
    else
        printfn "\nContents of %s %s:" (Path.GetFileName fileName) message
        for line in File.ReadAllLines fileName do
            printfn "%s" (line.Trim())

removeWork ()
Directory.CreateDirectory "work_fsx" |> ignore
File.Copy("rsc/input_original.txt", "work_fsx/input.txt")

printFile "work_fsx/input.txt" "before removal"
removeLines "work_fsx/input.txt" 2 3
printFile "work_fsx/input.txt" "after removal of 3 lines starting from the second"
removeWork ()
