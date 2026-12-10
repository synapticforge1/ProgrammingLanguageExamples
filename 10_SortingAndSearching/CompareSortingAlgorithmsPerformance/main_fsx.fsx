// Rosetta Code: Compare sorting algorithms' performance - https://rosettacode.org/wiki/Compare_sorting_algorithms'_performance
// Transliterated from main_c.c (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Diagnostics

let swap (a: int[]) i j =
    let t = a.[i]
    a.[i] <- a.[j]
    a.[j] <- t

let bubbleSort (a: int[]) =
    let mutable n = a.Length
    while n <> 0 do
        let mutable n2 = 0
        for i in 1 .. n - 1 do
            if a.[i - 1] > a.[i] then
                swap a i (i - 1)
                n2 <- i
        n <- n2

let insertionSort (a: int[]) =
    for index in 1 .. a.Length - 1 do
        let value = a.[index]
        let mutable sub = index - 1
        while sub >= 0 && a.[sub] > value do
            a.[sub + 1] <- a.[sub]
            sub <- sub - 1
        a.[sub + 1] <- value

let rec quickRec (a: int[]) first last =
    if last - first >= 1 then
        let pivot = a.[first + (last - first) / 2]
        let mutable left = first
        let mutable right = last
        while left <= right do
            while a.[left] < pivot do left <- left + 1
            while a.[right] > pivot do right <- right - 1
            if left <= right then
                swap a left right
                left <- left + 1
                right <- right - 1
        if first < right then quickRec a first right
        if left < last then quickRec a left last

let quickSort (a: int[]) = quickRec a 0 (a.Length - 1)

let radixSort (a: int[]) =
    let output = Array.zeroCreate<int> a.Length
    let max = Array.max a
    let mutable exponent = 1
    while max / exponent > 0 do
        let count = Array.zeroCreate<int> 10
        for i in 0 .. a.Length - 1 do
            let d = (a.[i] / exponent) % 10
            count.[d] <- count.[d] + 1
        for i in 1 .. 9 do
            count.[i] <- count.[i] + count.[i - 1]
        for i in a.Length - 1 .. -1 .. 0 do
            let t = (a.[i] / exponent) % 10
            output.[count.[t] - 1] <- a.[i]
            count.[t] <- count.[t] - 1
        Array.blit output 0 a 0 a.Length
        exponent <- exponent * 10

let shellSort (a: int[]) =
    // Marcin Ciura's gap sequence
    for gap in [ 701; 301; 132; 57; 23; 10; 4; 1 ] do
        for i in gap .. a.Length - 1 do
            let temp = a.[i]
            let mutable j = i
            while j >= gap && a.[j - gap] > temp do
                a.[j] <- a.[j - gap]
                j <- j - gap
            a.[j] <- temp

// fixed-seed LCG instead of System.Random so every language produces the same sequence
let fillWithConst (n: int) = Array.create n 1
let fillWithRange (n: int) = Array.init n (fun i -> i + 1)
let shuffledRange (n: int) =
    let mutable state = 12345u
    Array.init n (fun _ ->
        state <- (state * 1103515245u + 12345u) &&& 0x7fffffffu
        1 + int ((state >>> 8) % uint32 (10 * n)))

let sequences = [ "All Ones", fillWithConst; "Ascending", fillWithRange; "Random", shuffledRange ]
let sorts =
    [ "Bubble", bubbleSort; "Insert", insertionSort; "Quick", quickSort; "Radix", radixSort; "Shell", shellSort ]

for n in [ 1; 10; 100; 300 ] do
    for (seqName, make) in sequences do
        for (sortName, sort) in sorts do
            let data = make n
            let sw = Stopwatch.StartNew()
            sort data
            sw.Stop()
            let ok = data |> Array.pairwise |> Array.forall (fun (x, y) -> x <= y)
            let sum = data |> Array.sumBy int64
            printfn "%s %s n=%d sorted=%s sum=%d" seqName sortName n (if ok then "true" else "false") sum
            eprintfn "time %s %s n=%d: %d us" seqName sortName n (sw.Elapsed.Ticks / 10L)
