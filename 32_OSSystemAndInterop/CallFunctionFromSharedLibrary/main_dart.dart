// Rosetta Code: Call a function in a shared library - https://rosettacode.org/wiki/Call_a_function_in_a_shared_library
// Adapted from the Rosetta Code Dart solution (GFDL 1.3), updated to load the library built by verify (D45) and to pass a C string. See ATTRIBUTION.md.
import 'dart:ffi';
import 'dart:io';

int handle = -1;

int myOpenImage(String path) {
  stderr.writeln('internal openimage opens $path');
  return ++handle;
}

void main() {
  final dir = Platform.environment['EXAMPLE_BUILD_DIR'] ?? '.';
  final name = Platform.isWindows ? 'fakeimglib.dll' : 'libfakeimglib.so';
  const path = 'path/to/image';
  int imghandle;
  try {
    final lib = DynamicLibrary.open('$dir/$name'); // Load library
    final int Function(Pointer<Uint8>) openimage = lib // Write Dart function binding
        .lookup<NativeFunction<Int32 Function(Pointer<Uint8>)>>('openimage') // Lookup function in library
        .asFunction(); // convert to Dart Function

    // A C string, allocated with the C runtime's malloc.
    final libc = Platform.isWindows ? DynamicLibrary.open('msvcrt.dll') : DynamicLibrary.process();
    final Pointer<Uint8> Function(int) malloc =
        libc.lookup<NativeFunction<Pointer<Uint8> Function(IntPtr)>>('malloc').asFunction();
    final void Function(Pointer<Uint8>) free =
        libc.lookup<NativeFunction<Void Function(Pointer<Uint8>)>>('free').asFunction();
    final bytes = [...path.codeUnits, 0];
    final p = malloc(bytes.length);
    p.asTypedList(bytes.length).setAll(0, bytes);
    imghandle = openimage(p);
    free(p);
  } on ArgumentError {
    // Either fakeimglib or openimage() is missing.
    imghandle = myOpenImage(path);
  }
  print('opened with handle $imghandle');
}
