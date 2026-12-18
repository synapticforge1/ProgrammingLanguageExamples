// Rosetta Code: Rename a file - https://rosettacode.org/wiki/Rename_a_file
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_fsx/ copy of docs/ (removed at the end) so the folder stays unchanged, and skips the filesystem root (needs administrator rights). Windows can briefly lock a just-written directory, so a failed rename is retried. Removal of the work folder is retried too (Windows can briefly hold a deleted file).
open System
open System.IO
open System.Threading

let rec retry (attempt: int) (f: unit -> unit) =
    try f ()
    with
    | :? IOException | :? UnauthorizedAccessException when attempt < 100 ->
        Thread.Sleep 20
        retry (attempt + 1) f

// Remove the work folder, retrying while it is still there (Windows can briefly hold a deleted file).
let removeWork () =
    let mutable attempt = 0
    while Directory.Exists "work_fsx" && attempt < 50 do
        try Directory.Delete("work_fsx", true)
        with
        | :? IOException | :? UnauthorizedAccessException -> ()
        if Directory.Exists "work_fsx" then Thread.Sleep 20
        attempt <- attempt + 1
    if Directory.Exists "work_fsx" then failwith "cannot remove work_fsx"

removeWork ()
Directory.CreateDirectory "work_fsx/docs" |> ignore
File.Copy("docs/input.txt", "work_fsx/docs/input.txt")

retry 0 (fun () -> File.Move("work_fsx/docs/input.txt", "work_fsx/docs/output.txt"))
printfn "Renamed docs/input.txt to docs/output.txt"
retry 0 (fun () -> Directory.Move("work_fsx/docs", "work_fsx/mydocs"))
printfn "Renamed docs to mydocs"
printfn "mydocs/output.txt exists: %s" (if File.Exists "work_fsx/mydocs/output.txt" then "true" else "false")
removeWork ()
printfn "Filesystem root: skipped (needs administrator rights)"
