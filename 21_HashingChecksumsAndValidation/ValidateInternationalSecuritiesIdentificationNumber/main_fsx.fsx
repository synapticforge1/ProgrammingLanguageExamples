// Rosetta Code: Validate International Securities Identification Number - https://rosettacode.org/wiki/Validate_International_Securities_Identification_Number
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let checkIsin (a: string) : bool =
    if a.Length <> 12 then false
    else
        let s = ResizeArray<int>()
        let mutable ok = true
        for i in 0 .. 11 do
            if ok then
                let c = a.[i]
                if c >= '0' && c <= '9' then
                    if i < 2 then ok <- false else s.Add(int c - int '0')
                elif c >= 'A' && c <= 'Z' then
                    if i = 11 then ok <- false
                    else
                        let k = int c - int 'A' + 10
                        s.Add(k / 10)
                        s.Add(k % 10)
                else ok <- false
        if not ok then false
        else
            let j = s.Count
            let mutable v = 0
            let mutable i = j - 2
            while i >= 0 do
                let k = 2 * s.[i]
                v <- v + (if k > 9 then k - 9 else k)
                i <- i - 2
            i <- j - 1
            while i >= 0 do
                v <- v + s.[i]
                i <- i - 2
            v % 10 = 0

let tests = [ "US0378331005"; "US0373831005"; "U50378331005"; "US03378331005"; "AU0000XVGZA3"; "AU0000VXGZA3"; "FR0000988040" ]
let shown = tests |> List.map (fun t -> if checkIsin t then "True" else "False")
printfn "[%s]" (String.concat ", " shown)
