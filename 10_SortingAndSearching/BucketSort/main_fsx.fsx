// Original example from this collection (not a Rosetta Code task): Bucket sort
// Transliterated from main_py.py.
let insertionSort (bucket: ResizeArray<float>) =
    for i in 1 .. bucket.Count - 1 do
        let value = bucket[i]
        let mutable j = i - 1
        while j >= 0 && value < bucket[j] do
            bucket[j + 1] <- bucket[j]
            j <- j - 1
        bucket[j + 1] <- value

let bucketSort (input: float list) =
    // Find the maximum value; it and the length of the list decide which value goes into which bucket
    let n = input.Length
    let size = List.max input / float n

    // Create n empty buckets
    let buckets = Array.init n (fun _ -> ResizeArray<float>())

    // Put the values into the buckets based on the size
    for x in input do
        let j = int (x / size)
        buckets[if j <> n then j else n - 1].Add x

    // Sort the values within each bucket
    Array.iter insertionSort buckets

    // Join the sorted buckets into a single list
    buckets |> Seq.concat |> List.ofSeq

let text numbers =
    "[" + (numbers |> List.map (sprintf "%.2f") |> String.concat ", ") + "]"

// The numbers must be 0 or more, with at least one above 0
for input in [ [ 1.20; 0.22; 0.43; 0.36; 0.39; 0.27 ]
               [ 29.0; 3.0; 11.5; 7.0; 3.0; 50.0; 18.25; 25.0; 0.0; 7.0 ] ] do
    printfn "ORIGINAL LIST:"
    printfn "%s" (text input)
    printfn "SORTED LIST:"
    printfn "%s" (text (bucketSort input))
