// Rosetta Code: Associative array/Creation - https://rosettacode.org/wiki/Associative_array/Creation
// Based on the Rosetta Code Dart solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
class Triple {
  final int gold, silver, bronze;
  Triple(this.gold, this.silver, this.bronze);
  @override
  String toString() => 'Triple(gold=$gold, silver=$silver, bronze=$bronze)';
}

void main() {
  // Dart map literals keep insertion order (LinkedHashMap).
  var olympicMedals = {
    'United States': Triple(1072, 859, 749), // type is inferred
  };
  olympicMedals['Soviet Union'] = Triple(473, 376, 355);
  olympicMedals['Great Britain'] = Triple(246, 276, 284);
  // update() adds the key through ifAbsent when it is not present
  olympicMedals.update('Germany', (value) => value, ifAbsent: () => Triple(252, 260, 270));

  olympicMedals.forEach((country, medals) => print('$country: $medals'));
}
