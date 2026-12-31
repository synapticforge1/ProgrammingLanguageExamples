// Rosetta Code: Synchronous concurrency - https://rosettacode.org/wiki/Synchronous_concurrency
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.IO
open System.Threading.Tasks
open System.Collections.Concurrent

// The printer unit: prints every line it receives (null ends the stream), then sends back the count.
let consoleWriter (input: BlockingCollection<string>) (output: BlockingCollection<int>) =
    let mutable n = 0
    let mutable line = input.Take()
    while not (isNull line) do
        Console.WriteLine line
        n <- n + 1
        line <- input.Take()
    output.Add n

// The reader unit: sends every line of the file, then reports the count the printer sends back.
let fileReader (input: BlockingCollection<int>) (output: BlockingCollection<string>) =
    use file = new StreamReader("rsc/input.txt")
    let mutable line = file.ReadLine()
    while not (isNull line) do
        output.Add line
        line <- file.ReadLine()
    output.Add null
    Console.WriteLine("Printed {0} lines.", input.Take())

let toWriter = new BlockingCollection<string>()
let fromWriter = new BlockingCollection<int>()
let writer = Task.Factory.StartNew((fun () -> consoleWriter toWriter fromWriter), TaskCreationOptions.LongRunning)
let reader = Task.Factory.StartNew((fun () -> fileReader fromWriter toWriter), TaskCreationOptions.LongRunning)
Task.WaitAll(writer, reader)
