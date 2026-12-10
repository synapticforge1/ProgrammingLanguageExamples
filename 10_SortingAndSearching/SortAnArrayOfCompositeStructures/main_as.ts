// Rosetta Code: Sort an array of composite structures - https://rosettacode.org/wiki/Sort_an_array_of_composite_structures
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Employee {
  constructor(public name: string, public category: string) {}
}

const employees: Employee[] = [
  new Employee("David", "Manager"), new Employee("Alice", "Sales"),
  new Employee("Joanna", "Director"), new Employee("Henry", "Admin"),
  new Employee("Tim", "Sales"), new Employee("Juan", "Admin"),
];
employees.sort((a: Employee, b: Employee): i32 => (a.name < b.name ? -1 : a.name > b.name ? 1 : 0));
for (let i = 0; i < employees.length; i++) {
  const e = employees[i];
  console.log(e.name.padEnd(6) + " : " + e.category);
}
