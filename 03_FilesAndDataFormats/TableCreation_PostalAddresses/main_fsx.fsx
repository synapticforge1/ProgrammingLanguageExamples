// Rosetta Code: Table creation/Postal addresses - https://rosettacode.org/wiki/Table_creation/Postal_addresses
// Transliterated from main_kt.kt (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in work_fsx/ (D82); removal retries (Windows can briefly hold a deleted file).
open System
open System.IO
open System.Text

Console.OutputEncoding <- UTF8Encoding(false)

let recordLength = 127 // 8 bytes id, 2 bytes text length, 117 bytes text
let fileName = "work_fsx/addresses.dat"

type Address = { Id: int64; Name: string; Street: string; City: string; State: string; ZipCode: string }

let toFixedLength (s: string) (n: int) = s.PadRight(n).Substring(0, n)

// Windows can briefly hold a deleted file, so removal retries.
let removeWork () =
    let mutable i = 0
    while i < 50 && Directory.Exists "work_fsx" do
        try Directory.Delete("work_fsx", true) with | :? IOException | :? UnauthorizedAccessException -> ()
        if Directory.Exists "work_fsx" then Threading.Thread.Sleep 20
        i <- i + 1
    if Directory.Exists "work_fsx" then failwith "cannot remove work_fsx"

let writeRecord (a: Address) =
    let text =
        toFixedLength a.Name 30 + toFixedLength a.Street 50 + toFixedLength a.City 25
        + a.State + toFixedLength a.ZipCode 10
    let body = Encoding.UTF8.GetBytes text
    let rec' = Array.zeroCreate<byte> (10 + body.Length)
    for i in 0 .. 7 do rec'.[i] <- byte ((a.Id >>> (56 - 8 * i)) &&& 0xffL)
    rec'.[8] <- byte (body.Length >>> 8)
    rec'.[9] <- byte (body.Length &&& 0xff)
    Array.blit body 0 rec' 10 body.Length
    use f = new FileStream(fileName, FileMode.Open, FileAccess.ReadWrite)
    f.Seek((a.Id - 1L) * int64 recordLength, SeekOrigin.Begin) |> ignore
    f.Write(rec', 0, rec'.Length)

let readRecord (id: int64) =
    let rec' = Array.zeroCreate<byte> recordLength
    do
        use f = new FileStream(fileName, FileMode.Open, FileAccess.Read)
        f.Seek((id - 1L) * int64 recordLength, SeekOrigin.Begin) |> ignore
        f.ReadExactly(rec', 0, recordLength)
    let mutable id2 = 0L
    for i in 0 .. 7 do id2 <- (id2 <<< 8) ||| int64 rec'.[i]
    if id <> id2 then
        printfn "Database is corrupt"
        exit 1
    let n = (int rec'.[8] <<< 8) ||| int rec'.[9]
    let text = Encoding.UTF8.GetString(rec', 10, n)
    { Id = id; Name = text.Substring(0, 30).TrimEnd(); Street = text.Substring(30, 50).TrimEnd()
      City = text.Substring(80, 25).TrimEnd(); State = text.Substring(105, 2); ZipCode = text.Substring(107).TrimEnd() }

removeWork ()
Directory.CreateDirectory "work_fsx" |> ignore
File.Create(fileName).Dispose()
let addresses =
    [ { Id = 1L; Name = "FSF Inc."; Street = "51 Franklin Street"; City = "Boston"; State = "MA"; ZipCode = "02110-1301" }
      { Id = 2L; Name = "The White House"; Street = "The Oval Office, 1600 Pennsylvania Avenue NW"; City = "Washington"; State = "DC"; ZipCode = "20500" } ]
// write the address records to the file
for a in addresses do writeRecord a

// now read them back in reverse order and print them out
for i in 2L .. -1L .. 1L do
    let a = readRecord i
    printfn "Id       : %d" a.Id
    printfn "Name     : %s" a.Name
    printfn "Street   : %s" a.Street
    printfn "City     : %s" a.City
    printfn "State    : %s" a.State
    printfn "Zip Code : %s" a.ZipCode
    printfn ""
removeWork ()
