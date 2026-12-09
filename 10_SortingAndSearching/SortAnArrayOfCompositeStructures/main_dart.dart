// Rosetta Code: Sort an array of composite structures - https://rosettacode.org/wiki/Sort_an_array_of_composite_structures
// Transliterated from main_rs.rs (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Employee {
  final String name, category;
  Employee(this.name, this.category);
}

void main() {
  final employees = [
    Employee("David", "Manager"), Employee("Alice", "Sales"), Employee("Joanna", "Director"),
    Employee("Henry", "Admin"), Employee("Tim", "Sales"), Employee("Juan", "Admin"),
  ];
  employees.sort((a, b) => a.name.compareTo(b.name));
  for (final e in employees) {
    print("${e.name.padRight(6)} : ${e.category}");
  }
}
