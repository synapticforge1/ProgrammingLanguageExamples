// Rosetta Code: Program termination - https://rosettacode.org/wiki/Program_termination
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Dart has no exit hooks and exit() skips finally blocks, so the cleanup function is called just before exit(0).
import 'dart:io';

void cleanup() {
  print('Cleanup: exit handler ran');
}

Future<void> main() async {
  final problem = true;
  print('The program is running');
  if (problem) {
    print('A problem occurred: exiting early with status 0');
    cleanup();
    await stdout.flush();
    exit(0);
  }
  print("This line won't be printed");
}
