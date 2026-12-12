// Rosetta Code: Text processing/1 - https://rosettacode.org/wiki/Text_processing/1
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Globalization
open System.IO
open System.Text

let sb = StringBuilder()
let mutable grandTotal = 0.0
let mutable readings = 0
let mutable date = ""
let mutable run = 0
let mutable maxRun = -1
let mutable finishLine = ""

for raw in File.ReadLines("rsc/readings.txt") do
    let fields = raw.Split([| ' '; '\t'; '\r' |], StringSplitOptions.RemoveEmptyEntries)
    if fields.Length > 0 then
        date <- fields.[0]
        if fields.Length = 49 then
            let mutable accept = 0
            let mutable total = 0.0
            for i in 1 .. 2 .. fields.Length - 1 do
                if Int32.Parse(fields.[i + 1]) >= 1 then
                    accept <- accept + 1
                    total <- total + Double.Parse(fields.[i], CultureInfo.InvariantCulture)
                    if run > maxRun then
                        maxRun <- run
                        finishLine <- date
                    run <- 0
                else
                    run <- run + 1
            grandTotal <- grandTotal + total
            readings <- readings + accept
            let avg = if accept > 0 then total / float accept else 0.0
            let f3 (x: float) = x.ToString("F3", CultureInfo.InvariantCulture)
            sb.Append(sprintf "Line:  %s  Reject: %2d  Accept: %2d  Line_tot: %7s  Line_avg: %7s\n" date (24 - accept) accept (f3 total) (f3 avg)) |> ignore
        else
            sb.Append(sprintf "Line:  %s does not have 49 fields and has been ignored\n" date) |> ignore

if run > maxRun then
    maxRun <- run
    finishLine <- date

let f3 (x: float) = x.ToString("F3", CultureInfo.InvariantCulture)
let average = if readings > 0 then grandTotal / float readings else 0.0
sb.Append("\nFile     = readings.txt\n") |> ignore
sb.Append(sprintf "Total    = %7s\n" (f3 grandTotal)) |> ignore
sb.Append(sprintf "Readings = %d\n" readings) |> ignore
sb.Append(sprintf "Average  = %-7s\n" (f3 average)) |> ignore
sb.Append(sprintf "\nMaximum run of %d consecutive false readings\n" maxRun) |> ignore
sb.Append(sprintf "ends at line starting with date: %s\n" finishLine) |> ignore
Console.Out.Write(sb.ToString())
