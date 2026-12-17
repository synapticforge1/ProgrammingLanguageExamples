// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Based on the Rosetta Code F# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed: the menu layout, the Exit item and the loop follow main_py.py (same output in every language).
open System

let rec menuChoice (options : string list) =
    if options = [] then ""
    else
        printf "\n   M E N U\n\n"
        for i = 0 to options.Length - 1 do
            printf "%d: %s\n" (i + 1) options.[i]

        printf "\nEnter your choice 1 - %d : " options.Length
        let line = Console.ReadLine()
        if isNull line then "Exit"
        else
        let input = Int32.TryParse(line)

        match input with
        | true, x when 1 <= x && x <= options.Length -> options.[x - 1]
        | _, _ -> menuChoice options

let rec loop options =
    let choice = menuChoice options
    if choice = "Exit" then printf "\nGoodbye!\n"
    else
        printf "\nYou chose : %s\n" choice
        loop options

loop ["fee fie"; "huff and puff"; "mirror mirror"; "tick tock"; "Exit"]
