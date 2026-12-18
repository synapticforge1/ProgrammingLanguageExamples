// Rosetta Code: Read a configuration file - https://rosettacode.org/wiki/Read_a_configuration_file
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

void main() {
  final lines = File('rsc/rosetta.conf').readAsLinesSync();

  // A LinkedHashMap keeps insertion order, like the Python dict.
  final map = <String, String>{'Needs Peeling': 'true'};
  for (final raw in lines) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('#') || line.startsWith(';')) continue;

    final space = line.indexOf(' ');
    final key = space < 0 ? line : line.substring(0, space);
    final value = space < 0 ? '' : line.substring(space + 1);
    switch (key) {
      case 'FULLNAME':
        map['Full Name'] = value;
      case 'FAVOURITEFRUIT':
        map['Favorite Fruit'] = value;
      case 'NEEDSPEELING':
        map['Needs Peeling'] = value;
      case 'SEEDSREMOVED':
        map['Seeds Removed'] = value;
      case 'OTHERFAMILY':
        map['Other Family'] = '[' + value.split(',').map((s) => "'${s.trim()}'").join(', ') + ']';
      default:
        print('Encountered unexpected key $key=$value');
    }
  }

  map.forEach((key, value) {
    print('$key:');
    print(value);
    print('');
  });
}
