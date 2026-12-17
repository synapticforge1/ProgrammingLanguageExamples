// Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
// Written for this collection from the task description (Rosetta Code has no Dart solution; D67: a real window through the Win32 API with dart:ffi). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:ffi';

final user32 = DynamicLibrary.open('user32.dll');
final msvcrt = DynamicLibrary.open('msvcrt.dll');

final malloc = msvcrt.lookupFunction<Pointer<Uint8> Function(IntPtr), Pointer<Uint8> Function(int)>('malloc');
final createWindowEx = user32.lookupFunction<
    IntPtr Function(Uint32, Pointer<Uint16>, Pointer<Uint16>, Uint32, Int32, Int32, Int32, Int32, IntPtr, IntPtr, IntPtr, IntPtr),
    int Function(int, Pointer<Uint16>, Pointer<Uint16>, int, int, int, int, int, int, int, int, int)>('CreateWindowExW');
final getWindowText = user32.lookupFunction<Int32 Function(IntPtr, Pointer<Uint16>, Int32), int Function(int, Pointer<Uint16>, int)>('GetWindowTextW');
final peekMessage = user32.lookupFunction<Int32 Function(Pointer<Uint8>, IntPtr, Uint32, Uint32, Uint32), int Function(Pointer<Uint8>, int, int, int, int)>('PeekMessageW');
final translateMessage = user32.lookupFunction<Int32 Function(Pointer<Uint8>), int Function(Pointer<Uint8>)>('TranslateMessage');
final dispatchMessage = user32.lookupFunction<IntPtr Function(Pointer<Uint8>), int Function(Pointer<Uint8>)>('DispatchMessageW');
final sendMessage = user32.lookupFunction<IntPtr Function(IntPtr, Uint32, UintPtr, IntPtr), int Function(int, int, int, int)>('SendMessageW');
final isWindow = user32.lookupFunction<Int32 Function(IntPtr), int Function(int)>('IsWindow');

Pointer<Uint16> wide(String s) {
  final p = malloc((s.length + 1) * 2).cast<Uint16>();
  for (var i = 0; i < s.length; i++) {
    p[i] = s.codeUnitAt(i);
  }
  p[s.length] = 0;
  return p;
}

Future<void> main() async {
  const wsOverlappedWindow = 0x00CF0000;
  const wsVisible = 0x10000000;
  // STATIC is a system window class; DefWindowProc answers WM_CLOSE by destroying the window.
  final win = createWindowEx(0, wide('STATIC'), wide('Hello'), wsOverlappedWindow | wsVisible, 100, 100, 400, 300, 0, 0, 0, 0);
  if (win == 0) {
    print('Window not created');
    return;
  }
  final buf = malloc(128).cast<Uint16>();
  final n = getWindowText(win, buf, 64);
  print('Window created: ${String.fromCharCodes([for (var i = 0; i < n; i++) buf[i]])}');

  // keep the window open for about a second, handling its messages
  final msg = malloc(48);
  final end = DateTime.now().add(const Duration(seconds: 1));
  while (DateTime.now().isBefore(end)) {
    while (peekMessage(msg, 0, 0, 0, 1) != 0) {
      translateMessage(msg);
      dispatchMessage(msg);
    }
    await Future.delayed(const Duration(milliseconds: 10));
  }

  sendMessage(win, 0x0010, 0, 0); // WM_CLOSE: the request to close
  print(isWindow(win) != 0 ? 'Window still open' : 'Window closed');
}
