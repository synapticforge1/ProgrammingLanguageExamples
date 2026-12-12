// Rosetta Code: Parallel brute force - https://rosettacode.org/wiki/Parallel_brute_force
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The hash is System.Security.Cryptography.SHA256.
open System
open System.Security.Cryptography
open System.Threading.Tasks

let hashes =
    [| "1115dd800feaacefdf481f1f9070374a2a81e27880f187396db67958b207cbad"
       "3a7bd3e2360a3d29eea436fcfb7e44c735d117c42d1c1835420b6b9942dd4f1b"
       "74e1bb62f8dabb8125a58852b63bdf6eaef667cb56ac7f7cdba6d7305c50a22f" |]
let digests = hashes |> Array.map Convert.FromHexString
// found.[m] is the password for hash m; each slot is written by at most one task.
let found : string[] = Array.create hashes.Length null

// One parallel iteration per first letter.
Parallel.For(0, 26, fun a ->
    let pw = [| byte (97 + a); 97uy; 97uy; 97uy; 97uy |]
    let digest : byte[] = Array.zeroCreate 32
    for b in 97uy .. 122uy do
        pw.[1] <- b
        for c in 97uy .. 122uy do
            pw.[2] <- c
            for d in 97uy .. 122uy do
                pw.[3] <- d
                for e in 97uy .. 122uy do
                    pw.[4] <- e
                    SHA256.HashData(ReadOnlySpan<byte>(pw), Span<byte>(digest)) |> ignore
                    for m in 0 .. digests.Length - 1 do
                        if digest = digests.[m] then
                            found.[m] <- Text.Encoding.ASCII.GetString pw) |> ignore

// Print in the task's hash order, not in the order the tasks finish.
for m in 0 .. hashes.Length - 1 do
    if not (isNull found.[m]) then printfn "%s => %s" found.[m] hashes.[m]
