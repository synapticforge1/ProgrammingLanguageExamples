// Rosetta Code: Update a configuration file - https://rosettacode.org/wiki/Update_a_configuration_file
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in a fresh work_fsx/ folder (D82): copies rsc/config.txt there, updates that file in place, prints it back and removes work_fsx/ (retries removal: Windows can briefly hold a deleted file).
open System
open System.Collections.Generic
open System.IO
open System.Text.RegularExpressions

type Entry(text: string, value: string option, isOption: bool, disabled: bool) =
    member val Text = text
    member val Value = value with get, set
    member val Disabled = disabled with get, set
    member this.Render() =
        if isOption then
            (if this.Disabled then "; " else "") + this.Text + (match this.Value with Some v -> " " + v | None -> "")
        else this.Text

let contents = List<Entry>()
let options = Dictionary<string, Entry>()
let reOption = Regex(@"^\s*(;*)\s*(\w+)(?:\s+(.+?))?\s*$", RegexOptions.ECMAScript)

let addOption (name: string) (value: string option) (disabled: bool) =
    let name = name.ToUpperInvariant()
    let opt = Entry(name, value, true, disabled)
    options.[name] <- opt
    contents.Add opt

let setOption (name: string) (value: string option) (disabled: bool) =
    match options.TryGetValue(name.ToUpperInvariant()) with
    | true, opt ->
        opt.Value <- value
        opt.Disabled <- disabled
    | _ -> addOption name value disabled

let parseLine (line: string) =
    // keep printable ASCII (and white space) only, like Python's string.printable
    let s = String(line.Trim().ToCharArray() |> Array.filter (fun c -> (c >= ' ' && c < '\u007f') || (c >= '\t' && c <= '\r')))
    let m = reOption.Match s
    if m.Success then
        let name = m.Groups.[2].Value.ToUpperInvariant()
        if not (options.ContainsKey name) then
            addOption name (if m.Groups.[3].Success then Some m.Groups.[3].Value else None) (m.Groups.[1].Value.Length > 0)
    elif not (s.StartsWith ";") then
        contents.Add(Entry(line.TrimEnd(), None, false, false))

// Remove the work folder, retrying (Windows can briefly hold a deleted file).
let removeWork () =
    let mutable n = 0
    let mutable fin = false
    while not fin && n < 50 do
        try (if Directory.Exists "work_fsx" then Directory.Delete("work_fsx", true)) with _ -> ()
        let there = try Directory.Exists "work_fsx" with _ -> true
        if not there then fin <- true else (System.Threading.Thread.Sleep 20; n <- n + 1)
    if not fin && Directory.Exists "work_fsx" then Directory.Delete("work_fsx", true)

removeWork ()
Directory.CreateDirectory "work_fsx" |> ignore
File.Copy("rsc/config.txt", "work_fsx/config.txt")
for line in File.ReadLines "work_fsx/config.txt" do parseLine line
setOption "needspeeling" None true
setOption "seedsremoved" None false
setOption "numberofbananas" (Some "1024") false
setOption "numberofstrawberries" (Some "62000") false
File.WriteAllText("work_fsx/config.txt", String.Join("\n", contents |> Seq.map (fun e -> e.Render())) + "\n")
printf "%s" (File.ReadAllText "work_fsx/config.txt")
removeWork ()
