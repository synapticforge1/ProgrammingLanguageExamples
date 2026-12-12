// Rosetta Code: Stream merge - https://rosettacode.org/wiki/Stream_merge
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// N-stream merge over lazy sequences: keep one buffered item per stream, emit the smallest, refill from that stream.
let merge (streams: seq<string> list) : seq<string> =
    seq {
        let its = streams |> List.map (fun s -> s.GetEnumerator())
        let heads = its |> List.map (fun e -> if e.MoveNext() then Some e.Current else None) |> Array.ofList
        let its = Array.ofList its
        let mutable go = true
        while go do
            let mutable best = -1
            for i in 0 .. heads.Length - 1 do
                match heads.[i] with
                | Some v when best < 0 || v < heads.[best].Value -> best <- i
                | _ -> ()
            if best < 0 then go <- false
            else
                yield heads.[best].Value
                heads.[best] <- (if its.[best].MoveNext() then Some its.[best].Current else None)
    }

for item in merge [ Seq.ofList [ "ant"; "cat"; "emu"; "hen" ]
                    Seq.ofList [ "bee"; "cat"; "dog"; "hen"; "owl" ]
                    Seq.ofList [ "ape"; "bat"; "dog"; "fox"; "yak" ] ] do
    printfn "%s" item
