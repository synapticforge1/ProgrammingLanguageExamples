// Rosetta Code: Truncate a file - https://rosettacode.org/wiki/Truncate_a_file
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.IO

let truncateFile (path: string) (length: int64) =
    if not (File.Exists path) then
        printfn "File not found"
    else
        use fileStream = new FileStream(path, FileMode.Open, FileAccess.Write)
        if fileStream.Length <= length then
            printfn "Requested file size isn't less than existing size"
        else
            fileStream.SetLength length
            printfn "Truncated test.txt to %d bytes" length

// retries removal (Windows can briefly hold a deleted file)
let removeWork () =
    let mutable i = 0
    while Directory.Exists "work_fsx" && i < 50 do
        (try Directory.Delete("work_fsx", true) with | :? IOException | :? UnauthorizedAccessException -> ())
        if Directory.Exists "work_fsx" then Threading.Thread.Sleep 20
        i <- i + 1
    if Directory.Exists "work_fsx" then Directory.Delete("work_fsx", true)

removeWork ()
Directory.CreateDirectory "work_fsx" |> ignore
let path = "work_fsx/test.txt"
File.Copy("rsc/test.txt", path)
printfn "before: test.txt has %d bytes" (FileInfo(path).Length)
truncateFile path 10L
printfn "after: test.txt has %d bytes: %s" (FileInfo(path).Length) (File.ReadAllText path)
truncateFile path 10L
truncateFile "work_fsx/missing.txt" 5L
removeWork ()
