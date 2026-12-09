// Rosetta Code: Sort an array of composite structures - https://rosettacode.org/wiki/Sort_an_array_of_composite_structures
// Transliterated from main_rs.rs (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
interface Employee {
  name: string;
  category: string;
}

const employees: Employee[] = [
  { name: "David", category: "Manager" }, { name: "Alice", category: "Sales" },
  { name: "Joanna", category: "Director" }, { name: "Henry", category: "Admin" },
  { name: "Tim", category: "Sales" }, { name: "Juan", category: "Admin" },
];
employees.sort((a, b) => (a.name < b.name ? -1 : a.name > b.name ? 1 : 0));
for (const e of employees) console.log(`${e.name.padEnd(6)} : ${e.category}`);
