// Rosetta Code: Web scraping - https://rosettacode.org/wiki/Web_scraping
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.IO
open System.Net.Http
open System.Text.RegularExpressions

let url = "https://www.timeanddate.com/worldclock/timezone/utc"
let saved = "rsc/utc_page.html"

let fetchLive () : string option =
    try
        use client = new HttpClient(Timeout = TimeSpan.FromSeconds 15.0)
        client.DefaultRequestHeaders.UserAgent.ParseAdd("Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120 Safari/537.36")
        Some(client.GetStringAsync(url).GetAwaiter().GetResult())
    with e ->
        eprintfn "live fetch failed, using saved page %s: %s" saved e.Message
        None

let offline =
    Environment.GetEnvironmentVariable "RC_OFFLINE" = "1"
    || Array.contains "--offline" (Environment.GetCommandLineArgs())

let page =
    match (if offline then None else fetchLive ()) with
    | Some p -> p
    | None -> File.ReadAllText saved

let t = Regex.Match(page, @"id=ct\s[^>]*>([^<]*)<")
let d = Regex.Match(page, @"id=ctdat>([^<]*)<")
if not t.Success || not d.Success then
    eprintfn "time not found in page"
    exit 1
printfn "%s %s UTC" d.Groups.[1].Value t.Groups.[1].Value
