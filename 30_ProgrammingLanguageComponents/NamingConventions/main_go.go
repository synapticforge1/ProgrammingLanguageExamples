// Rosetta Code: Naming conventions - https://rosettacode.org/wiki/Naming_conventions
// Transliterated from main_java.java (Rosetta Code has no Go solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "fmt"

// SolarDiameter is exported: a capital first letter is the export rule, enforced by the compiler.
const SolarDiameter = 1390000

type Planet int

const (
	Mercury Planet = iota
	Venus
	Earth
	Mars
)

var planetNames = [...]string{"Mercury", "Venus", "Earth", "Mars"}

type SolarSystem struct {
	planets []Planet // lower case: private to the package
}

func (s *SolarSystem) ShowSunDiameter() {
	fmt.Printf("use: The diameter of the sun is approximately %d km\n", SolarDiameter)
}

func line(kind, rule string) { fmt.Printf("%s: %s\n", kind, rule) }

func main() {
	solarSystem := SolarSystem{planets: []Planet{Mercury, Venus, Earth, Mars}}
	planetCount := len(solarSystem.planets)
	fmt.Println("Naming conventions: Go")
	line("module", "short, lower case package names without underscores (main, fmt); file names lower_snake_case")
	line("type", "MixedCaps, exported when capitalised (SolarSystem, Planet)")
	line("function", "MixedCaps; the first letter decides export (ShowSunDiameter exported, line private)")
	line("variable", "mixedCaps, short names in small scopes (planetCount, solarSystem)")
	line("constant", "MixedCaps, never ALL_CAPS (SolarDiameter, Earth)")
	line("private", "a lower-case first letter keeps a name inside the package (planets, planetNames); gofmt and golint check style")
	fmt.Printf("use: %d planets, home is %s\n", planetCount, planetNames[Earth])
	solarSystem.ShowSunDiameter()
}
