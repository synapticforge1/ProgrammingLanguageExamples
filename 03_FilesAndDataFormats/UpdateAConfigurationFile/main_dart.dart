// Rosetta Code: Update a configuration file - https://rosettacode.org/wiki/Update_a_configuration_file
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in a fresh work_dart/ folder (D82): copies rsc/config.txt there, updates that file in place, prints it back and removes work_dart/ (retries removal: Windows can briefly hold a deleted file).
import 'dart:io';

class Entry {
  String text; // the line, or the option name
  String? value;
  bool isOption;
  bool disabled;
  Entry(this.text, {this.value, this.isOption = false, this.disabled = false});

  String render() => isOption
      ? '${disabled ? '; ' : ''}$text${value == null ? '' : ' $value'}'
      : text;
}

final contents = <Entry>[];
final options = <String, Entry>{};
final reOption = RegExp(r'^\s*(;*)\s*(\w+)(?:\s+(.+?))?\s*$');

Entry addOption(String name, String? value, bool disabled) {
  name = name.toUpperCase();
  final opt = Entry(name, value: value, isOption: true, disabled: disabled);
  options[name] = opt;
  contents.add(opt);
  return opt;
}

void setOption(String name, String? value, bool disabled) {
  final opt = options[name.toUpperCase()];
  if (opt != null) {
    opt.value = value;
    opt.disabled = disabled;
  } else {
    addOption(name, value, disabled);
  }
}

void parseLine(String line) {
  // keep printable ASCII (and white space) only, like Python's string.printable
  final s = String.fromCharCodes(line.trim().codeUnits.where(
      (c) => (c >= 32 && c < 127) || (c >= 9 && c <= 13)));
  final m = reOption.firstMatch(s);
  if (m != null) {
    final name = m.group(2)!.toUpperCase();
    if (!options.containsKey(name)) {
      addOption(name, m.group(3), m.group(1)!.isNotEmpty);
    }
  } else if (!s.startsWith(';')) {
    contents.add(Entry(line.trimRight()));
  }
}

// Remove the work folder, retrying (Windows can briefly hold a deleted file).
void removeWork() {
  final dir = Directory('work_dart');
  for (var i = 0; i < 50; i++) {
    try {
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    } catch (_) {}
    var there = true;
    try {
      there = dir.existsSync();
    } catch (_) {}
    if (!there) return;
    sleep(const Duration(milliseconds: 20));
  }
  if (dir.existsSync()) dir.deleteSync(recursive: true);
}

void main() {
  removeWork();
  Directory('work_dart').createSync(recursive: true);
  File('rsc/config.txt').copySync('work_dart/config.txt');
  for (final line in File('work_dart/config.txt').readAsLinesSync()) {
    parseLine(line);
  }
  setOption('needspeeling', null, true);
  setOption('seedsremoved', null, false);
  setOption('numberofbananas', '1024', false);
  setOption('numberofstrawberries', '62000', false);
  File('work_dart/config.txt').writeAsStringSync(contents.map((e) => e.render()).join('\n') + '\n');
  stdout.write(File('work_dart/config.txt').readAsStringSync());
  removeWork();
}
