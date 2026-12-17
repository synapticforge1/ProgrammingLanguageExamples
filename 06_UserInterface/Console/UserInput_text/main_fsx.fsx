// Rosetta Code: User input/Text - https://rosettacode.org/wiki/User_input/Text
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System

Console.Write("Enter a Number: ")
match Int32.TryParse((Console.ReadLine() |> Option.ofObj |> Option.defaultValue "").Trim()) with
| true, number ->
    Console.Write("Enter a String: ")
    let str = Console.ReadLine() |> Option.ofObj |> Option.defaultValue ""
    Console.Write("\n--- Results ---\nYour input:\n " + string number + " " + str + "\n")
| _ -> Console.Write("Error: Please enter a valid integer for the number.\n")
