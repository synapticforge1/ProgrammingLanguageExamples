// Rosetta Code: CSV data manipulation - https://rosettacode.org/wiki/CSV_data_manipulation
// Transliterated from main_go.go (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in work_fsx/ on a copy of rsc/data.csv (D82); removal retries (Windows can briefly hold a deleted file).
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
    if Directory.Exists "work_fsx" then Directory.Delete("work_fsx", true)

// sum of a row of integers, or "NA" when a cell is not a number
let sumRow (row: string[]) =
    let parsed = row |> Array.map (fun s -> Int32.TryParse(s.Trim()))
    if parsed |> Array.forall fst then string (parsed |> Array.sumBy snd) else "NA"

removeWork ()
Directory.CreateDirectory "work_fsx" |> ignore
File.Copy("rsc/data.csv", "work_fsx/data.csv")

let rows = File.ReadAllLines "work_fsx/data.csv" |> Array.filter (fun l -> l <> "") |> Array.map (fun l -> l.Split ',')
let revised =
    rows |> Array.mapi (fun i row ->
        let extra = if i = 0 then "SUM" else sumRow row
        String.Join(",", Array.append row [| extra |]))
File.WriteAllLines("work_fsx/data_revised.csv", revised)

for line in File.ReadAllLines "work_fsx/data_revised.csv" do
    printf "%s\n" line

removeWork ()
