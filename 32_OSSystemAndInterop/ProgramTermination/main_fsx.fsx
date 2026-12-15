// Rosetta Code: Program termination - https://rosettacode.org/wiki/Program_termination
// Based on the Rosetta Code F# solution (GFDL 1.3), adapted to the shared output (D41: cleanup, then exit with status 0). See ATTRIBUTION.md.
// Cleanup is a ProcessExit handler; exit 0 (Environment.Exit) runs it, so the line after exit never prints.
open System

let problem = true
AppDomain.CurrentDomain.ProcessExit.Add(fun _ -> printfn "Cleanup: exit handler ran")
printfn "The program is running"
if problem then
    printfn "A problem occurred: exiting early with status 0"
    exit 0
printfn "This line won't be printed"
