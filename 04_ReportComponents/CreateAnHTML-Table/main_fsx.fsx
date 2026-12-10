// Rosetta Code: Create an HTML table - https://rosettacode.org/wiki/Create_an_HTML_table
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

// One fixed table of numbers (rows 1-5, columns X, Y, Z) instead of random values.
let data =
    [ [ 4821; 7305; 1962 ]; [ 9140; 2577; 6038 ]; [ 3316; 8891; 5724 ]
      [ 7059; 1483; 9276 ]; [ 2648; 6512; 3897 ] ]

let tag name (txt: string) (attr: string) = sprintf "<%s%s>%s</%s>" name attr txt name

let header =
    tag "tr" (",X,Y,Z".Split(',') |> Array.map (fun t -> tag "th" t "") |> String.concat "") "" + "\n"

let rows =
    data
    |> List.mapi (fun i row ->
        tag "tr" (tag "td" (string (i + 1)) " style=\"font-weight: bold;\""
                  + (row |> List.map (fun v -> tag "td" (string v) "") |> String.concat "")) "")
    |> String.concat "\n"

printfn "%s" (tag "table" ("\n" + header + rows + "\n") "")
