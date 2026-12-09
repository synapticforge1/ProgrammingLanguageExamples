// Rosetta Code: Sort stability - https://rosettacode.org/wiki/Sort_stability
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Dart's List.sort is not guaranteed stable, so ties are broken by original position.
List<(String, String)> stableSort(
    List<(String, String)> data, int Function((String, String), (String, String)) cmp) {
  final idx = List<int>.generate(data.length, (i) => i);
  idx.sort((a, b) {
    final c = cmp(data[a], data[b]);
    return c != 0 ? c : a.compareTo(b);
  });
  return [for (final i in idx) data[i]];
}

void show(String title, List<(String, String)> rows) {
  print(title);
  for (final r in rows) {
    print('${r.$1} ${r.$2}');
  }
}

void main() {
  final countryCity = [
    ('UK', 'London'),
    ('US', 'New York'),
    ('US', 'Birmingham'),
    ('UK', 'Birmingham'),
  ];
  final citySorted = stableSort(countryCity, (a, b) => a.$2.compareTo(b.$2));
  final countrySorted = stableSort(countryCity, (a, b) => a.$1.compareTo(b.$1));

  show('Original:', countryCity);
  print('');
  show('When sorted by city:', citySorted);
  print('');
  show('When sorted by country:', countrySorted);
}
