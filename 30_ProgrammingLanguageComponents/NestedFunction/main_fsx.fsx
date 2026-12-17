// Rosetta Code: Nested function - https://rosettacode.org/wiki/Nested_function
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let makeList (separator: string) =
    let mutable counter = 1

    let makeItem (item: string) =
        let result = string counter + separator + item + "\n"
        counter <- counter + 1
        result

    makeItem "first" + makeItem "second" + makeItem "third"

printf "%s" (makeList ". ")
