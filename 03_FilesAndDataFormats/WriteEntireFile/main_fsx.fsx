// Rosetta Code: Write entire file - https://rosettacode.org/wiki/Write_entire_file
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_fsx/ folder and removes it at the end, so the example folder stays unchanged. Retries removal (Windows can briefly hold a deleted file).
open System.IO

// Remove the work folder, retrying while it still exists (Windows can briefly hold a deleted file).
let removeWork () =
    let mutable i = 0
    while i < 50 && Directory.Exists "work_fsx" do
        try Directory.Delete("work_fsx", true) with :? IOException -> System.Threading.Thread.Sleep 20
        i <- i + 1
    if Directory.Exists "work_fsx" then failwith "cannot remove work_fsx"

removeWork ()
Directory.CreateDirectory "work_fsx" |> ignore

File.WriteAllText("work_fsx/filename.txt", "Old content, longer than the new text.")
printfn "wrote filename.txt (%d bytes)" (FileInfo("work_fsx/filename.txt").Length)

File.WriteAllText("work_fsx/filename.txt", "Sample text.")
printfn "overwrote filename.txt (%d bytes)" (FileInfo("work_fsx/filename.txt").Length)

printfn "read back: %s" (File.ReadAllText "work_fsx/filename.txt")
removeWork ()
