// Rosetta Code: Naming conventions - https://rosettacode.org/wiki/Naming_conventions
// Transliterated from main_java.java (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;

enum SOLAR_DIAMETER = 1390000;

enum Planet { mercury, venus, earth, mars }

class SolarSystem
{
    private Planet[] planets = [Planet.mercury, Planet.venus, Planet.earth, Planet.mars];

    int planetCount() const { return cast(int) planets.length; }

    void showSunDiameter() const
    {
        writefln("use: The diameter of the sun is approximately %d km", SOLAR_DIAMETER);
    }
}

void line(string kind, string rule)
{
    writefln("%s: %s", kind, rule);
}

void main()
{
    auto solarSystem = new SolarSystem();
    writeln("Naming conventions: D");
    line("module", "all lower case module and file names, no underscores (std.stdio, solarsystem)");
    line("type", "PascalCase classes, structs and interfaces (SolarSystem); enum members camelCase (earth)");
    line("function", "camelCase (showSunDiameter, planetCount)");
    line("variable", "camelCase (solarSystem)");
    line("constant", "the style guide asks for camelCase; older code uses UPPER_SNAKE_CASE (SOLAR_DIAMETER)");
    line("private", "the private keyword, no prefix (planets); a trailing underscore avoids a keyword clash (class_)");
    writefln("use: %d planets, home is %s", solarSystem.planetCount(), Planet.earth);
    solarSystem.showSunDiameter();
}
