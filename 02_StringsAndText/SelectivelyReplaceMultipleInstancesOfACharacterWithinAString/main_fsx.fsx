// Rosetta Code: Selectively replace multiple instances of a character within a string - https://rosettacode.org/wiki/Selectively_replace_multiple_instances_of_a_character_within_a_string
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System.Collections.Generic
open System.Text

let trString (oldString: string) (repDict: Map<char, Map<int, char>>) =
    let seen = Dictionary<char, int>()
    let newChars = StringBuilder()
    for c in oldString do
        let i = (match seen.TryGetValue c with | true, n -> n | _ -> 0) + 1
        seen[c] <- i
        let r =
            match repDict.TryFind c with
            | Some inner -> (match inner.TryFind i with | Some x -> x | None -> c)
            | None -> c
        newChars.Append(r) |> ignore
    newChars.ToString()

let rep =
    Map [ 'a', Map [ 1, 'A'; 2, 'B'; 4, 'C'; 5, 'D' ]
          'b', Map [ 1, 'E' ]
          'r', Map [ 2, 'F' ] ]

printfn "abracadabra -> %s" (trString "abracadabra" rep)
