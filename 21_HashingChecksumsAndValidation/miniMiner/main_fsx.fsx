// Original example from this collection (not a Rosetta Code task): miniMiner
// Transliterated from main_cs.cs. The SHA-256 is System.Security.Cryptography.
open System
open System.Security.Cryptography
open System.Text

// Returns the first nonce >= startNonce (stepping by stepBy, below limit) whose double SHA-256 hex digest
// starts with difficulty, or -1.
let mine (text: string) (difficulty: string) (startNonce: int64) (stepBy: int64) (limit: int64) : int64 =
    let mutable nonce = startNonce
    let mutable found = -1L
    let input = Array.zeroCreate<byte> 64
    let firstPass = Array.zeroCreate<byte> 32
    let finalHash = Array.zeroCreate<byte> 32
    let textBytes = Encoding.ASCII.GetBytes text
    while found < 0L && nonce < limit do
        // Create the input string: "Rosetta code" + nonce
        Buffer.BlockCopy(textBytes, 0, input, 0, textBytes.Length)
        let digits = Encoding.ASCII.GetBytes(nonce.ToString())
        Buffer.BlockCopy(digits, 0, input, textBytes.Length, digits.Length)
        let len = textBytes.Length + digits.Length

        // Double SHA-256: the second hash is of the raw bytes of the first
        SHA256.HashData(ReadOnlySpan<byte>(input, 0, len), Span<byte>(firstPass)) |> ignore
        SHA256.HashData(ReadOnlySpan<byte>(firstPass), Span<byte>(finalHash)) |> ignore

        // Compare the start of the hex digest with the difficulty string
        let mutable ok = true
        let mutable i = 0
        while ok && i < difficulty.Length do
            let nib = if i % 2 = 0 then int finalHash.[i / 2] >>> 4 else int finalHash.[i / 2] &&& 15
            let hc = if nib < 10 then char (int '0' + nib) else char (int 'a' + nib - 10)
            if hc <> difficulty.[i] then ok <- false
            i <- i + 1
        if ok then found <- nonce
        nonce <- nonce + stepBy
    found

let text = "Rosetta code"
let difficulty = "000000"
let rangeLimit = 13000000L

// PASS 1: EVEN
printfn "Starting PASS 1: Even numbers only..."
let r1 = mine text difficulty 0L 2L rangeLimit
if r1 >= 0L then
    printfn "Success! Found in Even Pass. Nonce: %d" r1
else
    // PASS 2: ODD
    printfn "Even Pass failed. Starting PASS 2: Odd numbers only..."
    let r2 = mine text difficulty 1L 2L rangeLimit
    if r2 >= 0L then
        printfn "Success! Found in Odd Pass. Nonce: %d" r2
    else
        printfn "No hash found within the range 0-%d" rangeLimit
