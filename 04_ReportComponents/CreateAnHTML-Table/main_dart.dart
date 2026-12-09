// Rosetta Code: Create an HTML table - https://rosettacode.org/wiki/Create_an_HTML_table
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// One fixed table of numbers (rows 1-5, columns X, Y, Z) instead of random values.
const data = [
  [4821, 7305, 1962], [9140, 2577, 6038], [3316, 8891, 5724],
  [7059, 1483, 9276], [2648, 6512, 3897],
];

String tag(String name, String txt, [String attr = '']) => '<$name$attr>$txt</$name>';

void main() {
  final header = tag('tr', ',X,Y,Z'.split(',').map((t) => tag('th', t)).join()) + '\n';
  final rows = [
    for (var i = 1; i <= 5; i++)
      tag('tr', tag('td', '$i', ' style="font-weight: bold;"') +
          data[i - 1].map((v) => tag('td', '$v')).join())
  ].join('\n');
  print(tag('table', '\n' + header + rows + '\n'));
}
