// Rosetta Code: Intersecting number wheels - https://rosettacode.org/wiki/Intersecting_number_wheels
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let turnWheels (wheels: (char * string) list) : seq<char> =
    let data = dict [ for (name, values) in wheels -> name, (ref 0, values) ]
    let rec turn (name: char) : char =
        let (pos, values) = data.[name]
        let c = values.[pos.Value]
        pos.Value <- (pos.Value + 1) % values.Length
        if System.Char.IsDigit c then c else turn c
    let primary = fst wheels.Head
    Seq.initInfinite (fun _ -> turn primary)

let show (group: string) (sequence: seq<char>) =
    printfn "Intersecting Number Wheel group:\n  %s" group
    printfn "  Generates:\n    %s ...\n" (sequence |> Seq.take 20 |> Seq.map string |> String.concat " ")

show "A: 1 2 3" (turnWheels [ ('A', "123") ])
show "A: 1 B 2; B: 3 4" (turnWheels [ ('A', "1B2"); ('B', "34") ])
show "A: 1 D D; D: 6 7 8" (turnWheels [ ('A', "1DD"); ('D', "678") ])
show "A: 1 B C; B: 3 4; C: 5 B" (turnWheels [ ('A', "1BC"); ('B', "34"); ('C', "5B") ])
