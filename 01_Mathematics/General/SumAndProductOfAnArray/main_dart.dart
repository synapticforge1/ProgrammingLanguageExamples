// Rosetta Code: Sum and product of an array - https://rosettacode.org/wiki/Sum_and_product_of_an_array
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main() {
  final numbers = [1, 2, 3, 4];
  final total = numbers.fold<int>(0, (a, b) => a + b);

  var product = 1;
  for (final i in numbers) {
    product *= i;
  }

  print(total);
  print(product);
}
