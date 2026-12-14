// Rosetta Code: Arrays - https://rosettacode.org/wiki/Arrays
// Based on the Rosetta Code Dart solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
void main() {
  // Dart uses Lists which dynamically resize by default
  final growable = [1];

  // Add to the list using the add method
  growable.add(3);

  // Assign to an existing element with the subscript operator
  growable[0] = 2;

  print(growable[0]);
}
