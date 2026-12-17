# Rosetta Code: Naming conventions - https://rosettacode.org/wiki/Naming_conventions
# Transliterated from main_py.py (Rosetta Code has no Julia solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const SOLAR_DIAMETER = 1390000

abstract type CelestialBody end

struct Planet <: CelestialBody
    name::String
end

mutable struct SolarSystem
    planets::Vector{Planet}
end

planet_count(s::SolarSystem) = length(s.planets)

show_sun_diameter() = println("use: The diameter of the sun is approximately $SOLAR_DIAMETER km")

# a trailing ! marks a function that mutates its argument
add_planet!(s::SolarSystem, p::Planet) = push!(s.planets, p)

line(kind, rule) = println("$kind: $rule")

solar_system = SolarSystem([Planet("Mercury"), Planet("Venus"), Planet("Earth")])
add_planet!(solar_system, Planet("Mars"))
println("Naming conventions: Julia")
line("module", "UpperCamelCase module names (SolarSystem); file names lower case (solar_system.jl)")
line("type", "UpperCamelCase (SolarSystem, Planet, CelestialBody)")
line("function", "lower_case, words often run together; a trailing ! mutates (planet_count, add_planet!)")
line("variable", "lower_snake_case (solar_system)")
line("constant", "UPPER_SNAKE_CASE for const globals (SOLAR_DIAMETER)")
line("private", "no private keyword: a leading underscore (_helper) or an unexported name hides it from using")
println("use: $(planet_count(solar_system)) planets, home is $(solar_system.planets[3].name)")
show_sun_diameter()
