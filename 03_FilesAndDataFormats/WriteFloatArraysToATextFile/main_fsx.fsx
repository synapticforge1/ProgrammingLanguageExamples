// Rosetta Code: Write float arrays to a text file - https://rosettacode.org/wiki/Write_float_arrays_to_a_text_file
// Based on the Rosetta Code F# solution (GFDL 1.3), adapted to work in work_fsx/ (D82), read back and printed; removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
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

let x = [ 1.; 2.; 3.; 1e11 ]
let y = List.map System.Math.Sqrt x

let xprecision = 3
let yprecision = 5

do
    use file = File.CreateText("work_fsx/sqrt.dat")
    file.NewLine <- "\n"
    let line = sprintf "%.*g\t%.*g"
    List.iter2 (fun x y -> file.WriteLine (line xprecision x yprecision y)) x y

// check: read the file back and print it
for l in File.ReadAllLines "work_fsx/sqrt.dat" do printfn "%s" l
removeWork ()
