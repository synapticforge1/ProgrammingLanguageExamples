// Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Win32 API through dart:ffi, on the predefined STATIC window class; D67: the window closes itself after a second.
import 'dart:ffi';
import 'dart:io';

final user32 = DynamicLibrary.open('user32.dll');
final kernel32 = DynamicLibrary.open('kernel32.dll');
final crt = DynamicLibrary.open('msvcrt.dll');

final malloc = crt.lookupFunction<Pointer Function(IntPtr), Pointer Function(int)>('malloc');
final free = crt.lookupFunction<Void Function(Pointer), void Function(Pointer)>('free');

final createWindow = user32.lookupFunction<
    IntPtr Function(Uint32, Pointer, Pointer, Uint32, Int32, Int32, Int32, Int32, IntPtr, IntPtr, IntPtr, IntPtr),
    int Function(int, Pointer, Pointer, int, int, int, int, int, int, int, int, int)>('CreateWindowExW');
final showWindow = user32.lookupFunction<Int32 Function(IntPtr, Int32), int Function(int, int)>('ShowWindow');
final updateWindow = user32.lookupFunction<Int32 Function(IntPtr), int Function(int)>('UpdateWindow');
final moveWindow = user32.lookupFunction<Int32 Function(IntPtr, Int32, Int32, Int32, Int32, Int32), int Function(int, int, int, int, int, int)>('MoveWindow');
final getWindowRect = user32.lookupFunction<Int32 Function(IntPtr, Pointer), int Function(int, Pointer)>('GetWindowRect');
final isWindowVisible = user32.lookupFunction<Int32 Function(IntPtr), int Function(int)>('IsWindowVisible');
final isIconic = user32.lookupFunction<Int32 Function(IntPtr), int Function(int)>('IsIconic');
final isZoomed = user32.lookupFunction<Int32 Function(IntPtr), int Function(int)>('IsZoomed');
final isWindow = user32.lookupFunction<Int32 Function(IntPtr), int Function(int)>('IsWindow');
final destroyWindow = user32.lookupFunction<Int32 Function(IntPtr), int Function(int)>('DestroyWindow');
final peekMessage = user32.lookupFunction<Int32 Function(Pointer, IntPtr, Uint32, Uint32, Uint32), int Function(Pointer, int, int, int, int)>('PeekMessageW');
final translateMessage = user32.lookupFunction<Int32 Function(Pointer), int Function(Pointer)>('TranslateMessage');
final dispatchMessage = user32.lookupFunction<IntPtr Function(Pointer), int Function(Pointer)>('DispatchMessageW');

const wsOverlappedWindow = 0x00CF0000;
const swHide = 0, swMaximize = 3, swShow = 5, swMinimize = 6, swRestore = 9;

Pointer wide(String s) {
  final units = s.codeUnits;
  final p = malloc((units.length + 1) * 2);
  final a = p.cast<Uint16>().asTypedList(units.length + 1);
  for (var i = 0; i < units.length; i++) {
    a[i] = units[i];
  }
  a[units.length] = 0;
  return p;
}

void pump(Pointer msg) {
  while (peekMessage(msg, 0, 0, 0, 1) != 0) {
    translateMessage(msg);
    dispatchMessage(msg);
  }
}

String tf(int n) => n != 0 ? 'true' : 'false';

void main() {
  final className = wide('STATIC');
  final title = wide('Universal Window Manager');
  final msg = malloc(48);
  final rect = malloc(16);
  final r = rect.cast<Int32>().asTypedList(4);

  final hwnd = createWindow(0, className, title, wsOverlappedWindow, 0, 0, 400, 300, 0, 0, 0, 0);
  if (hwnd == 0) {
    print('Window creation failed');
    return;
  }
  showWindow(hwnd, swShow);
  updateWindow(hwnd);
  pump(msg);
  print('Window created: Universal Window Manager');

  showWindow(hwnd, swHide);
  print('Window hidden: visible=${tf(isWindowVisible(hwnd))}');

  showWindow(hwnd, swShow);
  print('Window shown: visible=${tf(isWindowVisible(hwnd))}');

  showWindow(hwnd, swMinimize);
  print('Window minimized: minimized=${tf(isIconic(hwnd))}');

  showWindow(hwnd, swRestore);
  print('Window restored: minimized=${tf(isIconic(hwnd))} maximized=${tf(isZoomed(hwnd))}');

  showWindow(hwnd, swMaximize);
  print('Window maximized: maximized=${tf(isZoomed(hwnd))}');

  showWindow(hwnd, swRestore);
  print('Window restored: minimized=${tf(isIconic(hwnd))} maximized=${tf(isZoomed(hwnd))}');

  moveWindow(hwnd, 100, 80, 400, 300, 1);
  getWindowRect(hwnd, rect);
  print('Window moved: x=${r[0]} y=${r[1]}');

  moveWindow(hwnd, 100, 80, 640, 480, 1);
  getWindowRect(hwnd, rect);
  print('Window resized: width=${r[2] - r[0]} height=${r[3] - r[1]}');

  pump(msg);
  sleep(const Duration(seconds: 1));

  destroyWindow(hwnd);
  pump(msg);
  print('Window closed: exists=${tf(isWindow(hwnd))}');
  free(className);
  free(title);
  free(msg);
  free(rect);
}
