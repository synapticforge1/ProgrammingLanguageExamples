// Rosetta Code: Convert seconds to compound duration - https://rosettacode.org/wiki/Convert_seconds_to_compound_duration
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let duration (seconds: int) : string =
    let units = [ "wk"; "d"; "hr"; "min"; "sec" ]
    let mutable rest = seconds
    let mutable t = []
    for dm in [ 60; 60; 24; 7 ] do
        t <- (rest % dm) :: t
        rest <- rest / dm
    t <- rest :: t
    List.zip t units
    |> List.filter (fun (num, _) -> num <> 0)
    |> List.map (fun (num, unit) -> sprintf "%d %s" num unit)
    |> String.concat ", "

for seconds in [ 7259; 86400; 6000000 ] do
    printfn "%7d sec = %s" seconds (duration seconds)
