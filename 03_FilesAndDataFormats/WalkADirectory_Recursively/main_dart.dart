// Rosetta Code: Walk a directory/Recursively - https://rosettacode.org/wiki/Walk_a_directory/Recursively
// Based on the Rosetta Code Dart solution (GFDL 1.3), adapted to walk the fixture tree rsc/music (no argument) and print the *.mp3 files as sorted relative paths. See ATTRIBUTION.md.
import 'dart:io' show Directory, File;

void main(List<String> args) {
  var dir = Directory('rsc/music');
  var found = <String>[];
  for (final cur in dir.listSync(recursive: true, followLinks: false)) {
    if (cur is File && cur.path.endsWith('.mp3')) {
      found.add(cur.path.substring(dir.path.length + 1).replaceAll('\\', '/'));
    }
  }
  found.sort();
  for (final f in found) {
    print(f);
  }
}
