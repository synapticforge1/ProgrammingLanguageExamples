// Rosetta Code: Sort an array of composite structures - https://rosettacode.org/wiki/Sort_an_array_of_composite_structures
// Transliterated from main_rs.rs (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
var employees = new List<Employee> {
    new("David", "Manager"), new("Alice", "Sales"), new("Joanna", "Director"),
    new("Henry", "Admin"), new("Tim", "Sales"), new("Juan", "Admin"),
};
employees.Sort((a, b) => string.CompareOrdinal(a.Name, b.Name));
foreach (var e in employees) Console.WriteLine($"{e.Name,-6} : {e.Category}");

record Employee(string Name, string Category);
