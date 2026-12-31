// Rosetta Code: Compiler/Simple file inclusion pre processor - https://rosettacode.org/wiki/Compiler/Simple_file_inclusion_pre_processor
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Syntax: include("file") with whitespace on both sides; one pass, no nested includes. Reads args[0] or rsc/input.txt.
import 'dart:io';

void main(List<String> args) {
  final input = File(args.isNotEmpty ? args[0] : 'rsc/input.txt').readAsStringSync();
  final output = input.replaceAllMapped(RegExp(r'(\s)include\("([^"]+)"\)(\s)'), (m) {
    try {
      return m[1]! + File(m[2]!).readAsStringSync() + m[3]!;
    } catch (y) {
      stderr.writeln('Warning: $y');
      return m[0]!;
    }
  });
  stdout.write(output);
}
