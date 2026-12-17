// Rosetta Code: Naming conventions - https://rosettacode.org/wiki/Naming_conventions
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

const int SOLAR_DIAMETER = 1390000;

enum Planet
{
    MERCURY,
    VENUS,
    EARTH,
    MARS,
}

struct SolarSystem
{
    Planet[4] planets;
}

fn int SolarSystem.planet_count(&self)
{
    return self.planets.len;
}

fn void show_sun_diameter()
{
    io::printfn("use: The diameter of the sun is approximately %d km", SOLAR_DIAMETER);
}

fn void line(String kind, String rule)
{
    io::printfn("%s: %s", kind, rule);
}

fn void main()
{
    SolarSystem solar_system = { { MERCURY, VENUS, EARTH, MARS } };
    io::printn("Naming conventions: C3");
    line("module", "lower_snake_case module names (std::io, solar_system)");
    line("type", "PascalCase structs, enums and unions (SolarSystem, Planet); the compiler requires a capital first letter");
    line("function", "snake_case, compiler-checked lower-case first letter (show_sun_diameter, planet_count)");
    line("variable", "snake_case, lower-case first letter (solar_system)");
    line("constant", "UPPER_SNAKE_CASE, compiler-checked (SOLAR_DIAMETER, EARTH)");
    line("private", "the @private attribute, no prefix; a leading _ is not required");
    io::printfn("use: %d planets, home is %s", solar_system.planet_count(), solar_system.planets[2]);
    show_sun_diameter();
}
