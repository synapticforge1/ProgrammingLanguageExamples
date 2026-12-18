// Rosetta Code: Simple database - https://rosettacode.org/wiki/Simple_database
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works on a copy of rsc/simdb.csv in work_fsx/ (D82, removed at the end; removal retries because Windows can briefly hold a deleted file). -h help text and Python's repr quoting rules are not reproduced.
open System
open System.IO
open System.Text

let utf8 = UTF8Encoding(false)
let stdout' = new StreamWriter(Console.OpenStandardOutput(), utf8, 4096, AutoFlush = false, NewLine = "\n")
let out (s: string) = stdout'.Write s
let work = "work_fsx"
let db = "work_fsx/simdb.csv"

type Args() =
    member val Command = "pa" with get, set
    member val Desc = "" with get, set
    member val Tag = "" with get, set
    member val Date = "" with get, set
    member val Fields = ResizeArray<string * string>() with get
    member val Interactive = false with get, set

// ---- CSV (quotes, doubled quotes, commas) ----
let parseCsv (s: string) =
    let rows = ResizeArray<string list>()
    let row = ResizeArray<string>()
    let f = StringBuilder()
    let mutable inq = false
    let mutable any = false
    let mutable i = 0
    while i < s.Length do
        let c = s.[i]
        if inq then
            if c = '"' then
                if i + 1 < s.Length && s.[i + 1] = '"' then (f.Append '"' |> ignore; i <- i + 1) else inq <- false
            else f.Append c |> ignore
        elif c = '"' then (inq <- true; any <- true)
        elif c = ',' then (row.Add(f.ToString()); f.Clear() |> ignore; any <- true)
        elif c = '\n' || c = '\r' then
            if c = '\r' && i + 1 < s.Length && s.[i + 1] = '\n' then i <- i + 1
            if any || f.Length > 0 then (row.Add(f.ToString()); rows.Add(List.ofSeq row))
            row.Clear(); f.Clear() |> ignore; any <- false
        else (f.Append c |> ignore; any <- true)
        i <- i + 1
    if any || f.Length > 0 then (row.Add(f.ToString()); rows.Add(List.ofSeq row))
    List.ofSeq rows

let csvLine (row: string list) =
    let q (f: string) = if f.IndexOfAny [| ','; '"'; '\r'; '\n' |] >= 0 then "\"" + f.Replace("\"", "\"\"") + "\"" else f
    String.Join(",", row |> List.map q) + "\n"

let readRows () = parseCsv (File.ReadAllText(db, utf8))
let fld (r: string list) i = if i < r.Length then r.[i] else ""

let printRecord (r: string list) =
    out (sprintf "\nDate: %s\nTag: %s\nDesc: %s\nFields: %s\n" (fld r 3) (fld r 1) (fld r 0) (fld r 2))

// ---- commands ----
let doAdd (a: Args) =
    // a Python dict: a repeated key keeps its first place and takes the last value
    let keys = ResizeArray<string>()
    let d = Collections.Generic.Dictionary<string, string>()
    for (k, v) in a.Fields do
        if not (d.ContainsKey k) then keys.Add k
        d.[k] <- v
    let fields = "{" + String.Join(", ", keys |> Seq.map (fun k -> sprintf "'%s': '%s'" k d.[k])) + "}"
    File.AppendAllText(db, csvLine [ a.Desc; a.Tag; fields; a.Date ], utf8)
    out "Added record to simdb.csv\n"

let doRemove (a: Args) =
    if a.Desc = "" then out "Error: -d (description) is required to identify the record to remove.\n"
    elif not (File.Exists db) then out "Database not found.\n"
    else
        File.WriteAllText(db, readRows () |> List.filter (fun r -> r.Head <> a.Desc) |> List.map csvLine |> String.concat "", utf8)
        out (sprintf "Removed records matching \"%s\"\n" a.Desc)

let doPl () =
    if not (File.Exists db) then out "Database empty or not found.\n"
    else
        match readRows () with
        | [] -> out "No records found.\n"
        | rows -> printRecord (List.last rows)

let doPt (a: Args) =
    if a.Tag = "" then out "Error: -t (tag) is required for this command.\n"
    elif not (File.Exists db) then out "Database not found.\n"
    else
        for r in readRows () do
            if r.Length > 1 && r.[1] = a.Tag then printRecord r

let doPa () =
    if not (File.Exists db) then out "Database not found.\n"
    else
        let recs = readRows () |> List.filter (fun r -> r.Length >= 4)
        if recs.IsEmpty then out "No records to display.\n"
        else
            // List.sortWith is stable
            for r in recs |> List.sortWith (fun x y -> String.CompareOrdinal(x.[3], y.[3])) do printRecord r

// returns false when the session should end
let runLogic (a: Args) =
    match a.Command with
    | "exit" -> out "Exiting...\n"; false
    | "add" ->
        if a.Date = "" then a.Date <- DateTime.UtcNow.ToString("yyyy-MM-dd'T'HH:mm:ss.ffffff") + "+00:00"
        doAdd a; true
    | "remove" -> doRemove a; true
    | "pl" -> doPl (); true
    | "pt" -> doPt a; true
    | "pa" -> doPa (); true
    | _ -> true

let parseArgs (t: string list) : Args option =
    let a = Args()
    let mutable have = false
    let mutable ok = true
    let mutable rest = t
    while ok && not rest.IsEmpty do
        match rest with
        | ("-d" | "--description") :: v :: tl -> a.Desc <- v; rest <- tl
        | ("-t" | "--tag") :: v :: tl -> a.Tag <- v; rest <- tl
        | ("-D" | "--date") :: v :: tl -> a.Date <- v; rest <- tl
        | ("-f" | "--field") :: k :: v :: tl -> a.Fields.Add((k, v)); rest <- tl
        | ("-i" | "--interactive") :: tl -> a.Interactive <- true; rest <- tl
        | ("add" | "remove" | "pl" | "pt" | "pa" | "exit" as s) :: tl when not have -> a.Command <- s; have <- true; rest <- tl
        | _ -> ok <- false
    if ok then Some a else None

// shlex.split: whitespace, 'single' and "double" quotes
let shlex (s: string) =
    let res = ResizeArray<string>()
    let cur = StringBuilder()
    let mutable inTok = false
    let mutable q = '\000'
    for c in s do
        if q <> '\000' then (if c = q then q <- '\000' else cur.Append c |> ignore)
        elif c = '\'' || c = '"' then (q <- c; inTok <- true)
        elif c = ' ' || c = '\t' then
            if inTok then (res.Add(cur.ToString()); cur.Clear() |> ignore; inTok <- false)
        else (cur.Append c |> ignore; inTok <- true)
    if inTok then res.Add(cur.ToString())
    List.ofSeq res

let startInteractive () =
    out "--- SimDB Interactive Mode (Type 'exit' to quit) ---\n"
    let mutable go = true
    while go do
        out "\nsimdb> "
        stdout'.Flush()
        match Console.In.ReadLine() with
        | null -> go <- false
        | l ->
            let line = l.Trim()
            if line <> "" then
                match parseArgs (shlex line) with
                | None -> eprintfn "simdb: invalid arguments"
                | Some a -> if not (runLogic a) then go <- false

let removeWork () =
    let mutable tries = 0
    let mutable gone = false
    while not gone && tries < 50 do
        (try (if Directory.Exists work then Directory.Delete(work, true)) with _ -> ())
        let there = try Directory.Exists work with _ -> true
        if there then (Threading.Thread.Sleep 20; tries <- tries + 1) else gone <- true
    if not gone && Directory.Exists work then Directory.Delete(work, true)

removeWork ()
Directory.CreateDirectory work |> ignore
File.Copy("rsc/simdb.csv", db, true)
match parseArgs (List.ofArray (Array.skip 1 fsi.CommandLineArgs)) with
| Some a -> if a.Interactive then startInteractive () else runLogic a |> ignore
| None -> ()
removeWork ()
stdout'.Flush()
