// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Written for this collection from the task description (D67: a real Win32 window through dart:ffi; the Rosetta Code Menu solutions are console menus). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:ffi';

final user32 = DynamicLibrary.open('user32.dll');
final kernel32 = DynamicLibrary.open('kernel32.dll');

final localAlloc = kernel32.lookupFunction<Pointer<Void> Function(Uint32, IntPtr), Pointer<Void> Function(int, int)>('LocalAlloc');
final sleep = kernel32.lookupFunction<Void Function(Uint32), void Function(int)>('Sleep');
final createWindowEx = user32.lookupFunction<
    Pointer<Void> Function(Uint32, Pointer<Void>, Pointer<Void>, Uint32, Int32, Int32, Int32, Int32, Pointer<Void>, Pointer<Void>, Pointer<Void>, Pointer<Void>),
    Pointer<Void> Function(int, Pointer<Void>, Pointer<Void>, int, int, int, int, int, Pointer<Void>, Pointer<Void>, Pointer<Void>, Pointer<Void>)>('CreateWindowExW');
final createMenu = user32.lookupFunction<Pointer<Void> Function(), Pointer<Void> Function()>('CreateMenu');
final createPopupMenu = user32.lookupFunction<Pointer<Void> Function(), Pointer<Void> Function()>('CreatePopupMenu');
final appendMenu = user32.lookupFunction<Int32 Function(Pointer<Void>, Uint32, IntPtr, Pointer<Void>), int Function(Pointer<Void>, int, int, Pointer<Void>)>('AppendMenuW');
final setMenu = user32.lookupFunction<Int32 Function(Pointer<Void>, Pointer<Void>), int Function(Pointer<Void>, Pointer<Void>)>('SetMenu');
final getMenuItemCount = user32.lookupFunction<Int32 Function(Pointer<Void>), int Function(Pointer<Void>)>('GetMenuItemCount');
final getMenuString = user32.lookupFunction<Int32 Function(Pointer<Void>, Uint32, Pointer<Uint16>, Int32, Uint32), int Function(Pointer<Void>, int, Pointer<Uint16>, int, int)>('GetMenuStringW');
final showWindow = user32.lookupFunction<Int32 Function(Pointer<Void>, Int32), int Function(Pointer<Void>, int)>('ShowWindow');
final postMessage = user32.lookupFunction<Int32 Function(Pointer<Void>, Uint32, IntPtr, IntPtr), int Function(Pointer<Void>, int, int, int)>('PostMessageW');
final peekMessage = user32.lookupFunction<Int32 Function(Pointer<Uint8>, Pointer<Void>, Uint32, Uint32, Uint32), int Function(Pointer<Uint8>, Pointer<Void>, int, int, int)>('PeekMessageW');
final destroyWindow = user32.lookupFunction<Int32 Function(Pointer<Void>), int Function(Pointer<Void>)>('DestroyWindow');
final isWindow = user32.lookupFunction<Int32 Function(Pointer<Void>), int Function(Pointer<Void>)>('IsWindow');

// zero-terminated UTF-16 copy of an ASCII string in memory from LocalAlloc
Pointer<Void> wide(String s) {
  final p = localAlloc(0x40, (s.length + 1) * 2);
  final w = p.cast<Uint16>();
  for (var i = 0; i < s.length; i++) {
    w[i] = s.codeUnitAt(i);
  }
  return p;
}

String menuString(Pointer<Void> popup, int id) {
  final buf = localAlloc(0x40, 128).cast<Uint16>();
  final n = getMenuString(popup, id, buf, 64, 0);
  return String.fromCharCodes([for (var i = 0; i < n; i++) buf[i]]);
}

void main() {
  final labels = ['1: fee fie', '2: huff and puff', '3: mirror mirror', '4: tick tock', '5: Exit'];
  final hwnd = createWindowEx(0, wide('STATIC'), wide('M E N U'), 0x10CF0000, 100, 100, 500, 450, nullptr, nullptr, nullptr, nullptr);
  final bar = createMenu();
  final popup = createPopupMenu();
  for (var i = 0; i < 5; i++) {
    appendMenu(popup, 0, i + 1, wide(labels[i]));
  }
  appendMenu(bar, 0x10, popup.address, wide('M E N U'));
  setMenu(hwnd, bar);
  showWindow(hwnd, 5);
  print('Window created: M E N U');

  print('Menu items: ${getMenuItemCount(popup)}');
  for (var i = 1; i <= 5; i++) {
    print(menuString(popup, i));
  }

  // choose item 3 as the user would: the menu sends WM_COMMAND with the item id
  postMessage(hwnd, 0x0111, 3, 0);
  final msg = localAlloc(0x40, 48).cast<Uint8>();
  while (true) {
    if (peekMessage(msg, nullptr, 0, 0, 1) != 0 && msg.cast<Uint32>()[2] == 0x0111) break;
  }
  final id = msg.elementAt(16).cast<Int64>().value;
  final text = menuString(popup, id);
  print('Menu item invoked: $id');
  print('You chose : ${text.substring(3)}');

  sleep(1000);
  destroyWindow(hwnd);
  print(isWindow(hwnd) != 0 ? 'Window open' : 'Window closed');
}
