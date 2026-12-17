// Rosetta Code: Terminal control/Positional read - https://rosettacode.org/wiki/Terminal_control/Positional_read
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:ffi';
import 'dart:io';

void main() {
  final grid = [
    'T@4;4G,XIJ', '>C+PE0)RM;', 'JEV6B/8E?H', 'FSC>41UIGR', 'V>41JMXMOW',
    'IY0*KH6M;B', '-6<UL*>DU7', 'MZ))<5D:B8', '.@UB/P6UQ)', '<9HYH)<ZJF',
  ];
  for (final line in grid) {
    print(line);
  }

  var c = grid[5][2]; // the program's own copy (D65 fallback)

  // On a real console, read the character back from the screen instead.
  if (Platform.isWindows && stdout.hasTerminal) {
    final k32 = DynamicLibrary.open('kernel32.dll');
    final getStdHandle = k32.lookupFunction<IntPtr Function(Int32), int Function(int)>('GetStdHandle');
    final getInfo = k32.lookupFunction<Int32 Function(IntPtr, Pointer<Int16>), int Function(int, Pointer<Int16>)>(
        'GetConsoleScreenBufferInfo');
    final readChar = k32.lookupFunction<
        Int32 Function(IntPtr, Pointer<Uint16>, Uint32, Uint32, Pointer<Uint32>),
        int Function(int, Pointer<Uint16>, int, int, Pointer<Uint32>)>('ReadConsoleOutputCharacterW');
    final localAlloc = k32.lookupFunction<Pointer<Void> Function(Uint32, IntPtr), Pointer<Void> Function(int, int)>('LocalAlloc');
    final localFree = k32.lookupFunction<Pointer<Void> Function(Pointer<Void>), Pointer<Void> Function(Pointer<Void>)>('LocalFree');
    final mem = localAlloc(0x40, 64); // LPTR: zeroed
    final info = mem.cast<Int16>(); // CONSOLE_SCREEN_BUFFER_INFO, 22 bytes
    final buf = Pointer<Uint16>.fromAddress(mem.address + 32);
    final len = Pointer<Uint32>.fromAddress(mem.address + 40);
    final conout = getStdHandle(-11); // STD_OUTPUT_HANDLE
    if (getInfo(conout, info) != 0) {
      final cursorY = info[3];
      final pos = 2 | (((cursorY - 10 + 5) & 0xffff) << 16); // column 3, row 6 of the grid
      if (readChar(conout, buf, 1, pos, len) != 0 && len.value > 0) {
        c = String.fromCharCode(buf.value);
      }
    }
    localFree(mem);
  }

  print('Character at column 3, row 6 = $c');
}
