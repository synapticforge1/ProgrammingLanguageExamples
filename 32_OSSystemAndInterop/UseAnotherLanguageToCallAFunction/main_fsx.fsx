// Rosetta Code: Use another language to call a function - https://rosettacode.org/wiki/Use_another_language_to_call_a_function
// Transliterated from main_c.c (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// D37: host.c (the task's C main) calls Query by starting this program: it reads the buffer capacity as a decimal line on stdin and prints the string and a newline if it fits, nothing if not.
open System
open System.Text

let query (data: byte[]) (length: byref<int>) : int =
    let message = Encoding.UTF8.GetBytes "Here am I"
    if length < message.Length then 0
    else
        Array.blit message 0 data 0 message.Length
        length <- message.Length
        1

match Int32.TryParse((Console.In.ReadLine() |> Option.ofObj |> Option.defaultValue "").Trim()) with
| true, size ->
    let data = Array.zeroCreate<byte> (max size 16)
    let mutable length = size
    if query data &length <> 0 then
        Console.Out.Write(Encoding.UTF8.GetString(data, 0, length) + "\n")
| _ -> ()
