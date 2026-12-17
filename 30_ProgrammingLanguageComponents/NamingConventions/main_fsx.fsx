// Rosetta Code: Naming conventions - https://rosettacode.org/wiki/Naming_conventions
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let solarDiameter = 1390000

type Planet =
    | Mercury
    | Venus
    | Earth
    | Mars

type SolarSystem(planets: Planet list) =
    let secretCount = planets.Length
    member _.PlanetCount = secretCount
    member _.ShowSunDiameter() =
        printfn "use: The diameter of the sun is approximately %d km" solarDiameter

let line (kind: string) (rule: string) = printfn "%s: %s" kind rule

let solarSystem = SolarSystem([ Mercury; Venus; Earth; Mars ])
printfn "Naming conventions: F#"
line "module" "PascalCase modules and namespaces (SolarSystem.Models); file names PascalCase"
line "type" "PascalCase types and union cases (SolarSystem, Planet, Earth)"
line "function" "camelCase let-bound functions (line); PascalCase members (ShowSunDiameter, PlanetCount)"
line "variable" "camelCase values and parameters (solarSystem, planets)"
line "constant" "camelCase let values (solarDiameter); [<Literal>] values are PascalCase"
line "private" "the private keyword, or a let binding in a class (secretCount); no prefix"
printfn "use: %d planets, home is %A" solarSystem.PlanetCount Earth
solarSystem.ShowSunDiameter()
