// Rosetta Code: Naming conventions - https://rosettacode.org/wiki/Naming_conventions
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to print a listing. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;

Console.WriteLine("Naming conventions: C#");
Console.WriteLine("module: PascalCase namespaces (SolarSystem.Models); one file per type");
Console.WriteLine("type: PascalCase for classes, structs and enums (Planet, Days); an I prefix for interfaces (IPrinter<T>); generic parameters start with T (Dictionary<TKey, TValue>)");
Console.WriteLine("function: PascalCase methods (ShowSunDiameter)");
Console.WriteLine("variable: camelCase locals and parameters (solarSystem, planetCount)");
Console.WriteLine("constant: PascalCase for const fields and enum members (SolarDiameter, Mercury); [Flags] enums are plural (Days)");
Console.WriteLine("private: an underscore plus camelCase for private fields (_planets)");
var solarSystem = new SolarSystem();
Console.WriteLine($"use: {solarSystem.PlanetCount} planets, home is {Planet.Earth}");
solarSystem.ShowSunDiameter();
var days = Days.Workdays;
Console.WriteLine($"use: Days.Workdays is {days}");
IPrinter<string> printer = new ConsolePrinter();
printer.Print("use: IPrinter<T> implemented by ConsolePrinter");
var map = new Dictionary<string, int> { ["sun"] = SolarSystem.SolarDiameter };
Console.WriteLine($"use: Dictionary<TKey, TValue> holds sun = {map["sun"]}");

public enum Planet {
    Mercury, Venus, Earth, Mars, Jupiter, Saturn, Uranus, Neptune
}

[Flags]
public enum Days {
    None = 0,
    Sunday = 1,
    Monday = 2,
    Tuesday = 4,
    Wednesday = 8,
    Thursday = 16,
    Friday = 32,
    Saturday = 64,
    Workdays = Monday | Tuesday | Wednesday | Thursday | Friday,
    AllWeek = Sunday | Saturday | Workdays
}

public interface IPrinter<T> {
    void Print(T item);
}

public class ConsolePrinter : IPrinter<string> {
    public void Print(string item) => Console.WriteLine(item);
}

public class SolarSystem {
    public const int SolarDiameter = 1390000;
    private readonly List<Planet> _planets = new() { Planet.Mercury, Planet.Venus, Planet.Earth, Planet.Mars };

    public int PlanetCount => _planets.Count;

    public void ShowSunDiameter() {
        Console.WriteLine($"use: The diameter of the sun is approximately {SolarDiameter} km");
    }
}
