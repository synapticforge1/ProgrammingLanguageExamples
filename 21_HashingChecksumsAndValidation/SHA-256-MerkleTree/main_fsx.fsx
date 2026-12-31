// Rosetta Code: SHA-256 Merkle tree - https://rosettacode.org/wiki/SHA-256_Merkle_tree
// Transliterated from main_cs.cs (Rosetta Code has no F# solution); SHA-256 comes from System.Security.Cryptography. Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.IO
open System.Security.Cryptography

let sha256MerkleTree (data: byte[]) (blockSize: int) : byte[] option =
    let digests = ResizeArray<byte[]>()
    let mutable pos = 0
    while pos < data.Length do
        let n = min blockSize (data.Length - pos)
        digests.Add(SHA256.HashData(ReadOnlySpan<byte>(data, pos, n)))
        pos <- pos + n
    let mutable length = digests.Count
    if length = 0 then
        None
    else
        while length > 1 do
            let mutable j = 0
            let mutable i = 0
            while i < length do
                let digest1 = digests.[i]
                if i + 1 < length then
                    digests.[j] <- SHA256.HashData(Array.append digest1 digests.[i + 1])
                else
                    digests.[j] <- digest1
                i <- i + 2
                j <- j + 1
            length <- j
        Some digests.[0]

let filename = "rsc/title.png"
match sha256MerkleTree (File.ReadAllBytes filename) 1024 with
| Some digest -> printfn "%s" ((Convert.ToHexString digest).ToLowerInvariant())
| None -> ()
