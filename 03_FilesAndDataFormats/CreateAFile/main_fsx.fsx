// Rosetta Code: Create a file - https://rosettacode.org/wiki/Create_a_file
// Transliterated from main_kt.kt (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in work_fsx/ and skips the filesystem root (D82); removal retries (Windows can briefly hold a deleted file).
open System
open System.IO

Console.OutputEncoding <- Text.UTF8Encoding(false)

// Windows can briefly hold a deleted file, so removal retries.
let removeWork () =
    let mutable i = 0
    while i < 50 && Directory.Exists "work_fsx" do
        try Directory.Delete("work_fsx", true) with | :? IOException | :? UnauthorizedAccessException -> ()
        if Directory.Exists "work_fsx" then Threading.Thread.Sleep 20
        i <- i + 1

removeWork ()
Directory.CreateDirectory "work_fsx" |> ignore

for path in [ "docs" ] do
    Directory.CreateDirectory(Path.Combine("work_fsx", path)) |> ignore
    printfn "%s successfully created" path

for path in [ "output.txt" ] do
    File.Create(Path.Combine("work_fsx", path)).Dispose()
    printfn "%s successfully created" path

printfn "Filesystem root skipped (D82): creating files there needs administrator rights"
removeWork ()
