// Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
// Adapted from the Rosetta Code Dart solution (GFDL 1.3), updated for this toolchain (D67: Win32 controls through dart:ffi; the RC solution needs Flutter, which is not installed). See ATTRIBUTION.md.
// The RC controls (a string field, a number field and a submit button) are kept. The program fills the fields
// itself, reads them back, prints what it read and closes the window after about one second.
import 'dart:ffi';
import 'dart:io';

final user32 = DynamicLibrary.open('user32.dll');
final kernel32 = DynamicLibrary.open('kernel32.dll');

typedef _CreateN = IntPtr Function(Uint32, Pointer<Uint16>, Pointer<Uint16>, Uint32, Int32, Int32, Int32, Int32, IntPtr, IntPtr, IntPtr, IntPtr);
typedef _CreateD = int Function(int, Pointer<Uint16>, Pointer<Uint16>, int, int, int, int, int, int, int, int, int);
final _create = user32.lookupFunction<_CreateN, _CreateD>('CreateWindowExW');
final _setText = user32.lookupFunction<Int32 Function(IntPtr, Pointer<Uint16>), int Function(int, Pointer<Uint16>)>('SetWindowTextW');
final _getText = user32.lookupFunction<Int32 Function(IntPtr, Pointer<Uint16>, Int32), int Function(int, Pointer<Uint16>, int)>('GetWindowTextW');
final _show = user32.lookupFunction<Int32 Function(IntPtr, Int32), int Function(int, int)>('ShowWindow');
final _destroy = user32.lookupFunction<Int32 Function(IntPtr), int Function(int)>('DestroyWindow');
final _peek = user32.lookupFunction<Int32 Function(Pointer<Void>, IntPtr, Uint32, Uint32, Uint32), int Function(Pointer<Void>, int, int, int, int)>('PeekMessageW');
final _translate = user32.lookupFunction<Int32 Function(Pointer<Void>), int Function(Pointer<Void>)>('TranslateMessage');
final _dispatch = user32.lookupFunction<IntPtr Function(Pointer<Void>), int Function(Pointer<Void>)>('DispatchMessageW');
final _wait = user32.lookupFunction<Uint32 Function(Uint32, Pointer<Void>, Int32, Uint32, Uint32), int Function(int, Pointer<Void>, int, int, int)>('MsgWaitForMultipleObjects');
final _alloc = kernel32.lookupFunction<Pointer<Void> Function(Uint32, IntPtr), Pointer<Void> Function(int, int)>('GlobalAlloc');
final _free = kernel32.lookupFunction<Pointer<Void> Function(Pointer<Void>), Pointer<Void> Function(Pointer<Void>)>('GlobalFree');

const wsChild = 0x40000000;
const wsVisible = 0x10000000;
const wsBorder = 0x00800000;
const wsOverlappedWindow = 0x00CF0000;
const esAutoHScroll = 0x80;
const esNumber = 0x2000;

Pointer<Uint16> wide(String s) {
  final p = _alloc(0x40, (s.length + 1) * 2).cast<Uint16>();
  for (var i = 0; i < s.length; i++) {
    p[i] = s.codeUnitAt(i);
  }
  return p;
}

int make(int style, String cls, String text, int x, int y, int w, int h, int parent) {
  final c = wide(cls), t = wide(text);
  final r = _create(0, c, t, style, x, y, w, h, parent, 0, 0, 0);
  _free(c.cast());
  _free(t.cast());
  return r;
}

void setText(int h, String s) {
  final p = wide(s);
  _setText(h, p);
  _free(p.cast());
}

String readBack(int h) {
  final p = _alloc(0x40, 512).cast<Uint16>();
  final n = _getText(h, p, 256);
  final s = String.fromCharCodes([for (var i = 0; i < n; i++) p[i]]);
  _free(p.cast());
  return s;
}

void main() {
  const child = wsChild | wsVisible;
  final win = make(wsOverlappedWindow | wsVisible, 'STATIC', 'Insert values', 100, 100, 360, 180, 0);
  make(child, 'STATIC', 'Enter a string', 10, 14, 110, 22, win);
  final stringInput = make(child | wsBorder | esAutoHScroll, 'EDIT', '', 130, 10, 200, 24, win);
  make(child, 'STATIC', 'Enter 75000', 10, 50, 110, 22, win);
  final numberInput = make(child | wsBorder | esNumber, 'EDIT', '', 130, 46, 200, 24, win);
  make(child, 'BUTTON', 'Submit Data', 130, 86, 90, 28, win);
  print('Window created');

  // The program fills the controls itself (no human at the keyboard).
  setText(stringInput, 'Hello, World');
  setText(numberInput, '75000');
  _show(win, 5);

  // Keep the window on screen and serviced for about one second.
  final msg = _alloc(0x40, 64);
  final clock = Stopwatch()..start();
  while (clock.elapsedMilliseconds < 1000) {
    while (_peek(msg, 0, 0, 0, 1) != 0) {
      _translate(msg);
      _dispatch(msg);
    }
    _wait(0, nullptr, 0, 20, 0x04FF);
  }
  _free(msg);

  // Read the controls back.
  final stringInputText = readBack(stringInput);
  final number = int.parse(readBack(numberInput));
  print('String entered: $stringInputText');
  print('Integer entered: $number');

  _destroy(win);
  print('Window closed');
  exit(0);
}
