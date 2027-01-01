// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The script below does what a user would: it opens the menu and clicks item 3. The page then calls uiSubmit, which ends the program.
// Note (Mac): it cannot open its window there. A Mac opens windows only on the program's first thread, and Dart starts main on another.
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

typedef Window = Pointer<Void>;
typedef NativeCallback = Void Function(Pointer<Uint8> id, Pointer<Uint8> arguments, Window window);

// verify.ts gives the path of the library it built; otherwise the system looks for it by name.
final webview = DynamicLibrary.open(Platform.environment['EXAMPLE_LIBRARY'] ??
    (Platform.isWindows ? 'webview.dll' : Platform.isMacOS ? 'libwebview.dylib' : 'libwebview.so'));
final create = webview.lookupFunction<Window Function(Int, Window), Window Function(int, Window)>('webview_create');
final destroy = webview.lookupFunction<Int Function(Window), int Function(Window)>('webview_destroy');
final run = webview.lookupFunction<Int Function(Window), int Function(Window)>('webview_run');
final terminate = webview.lookupFunction<Int Function(Window), int Function(Window)>('webview_terminate');
final setSize = webview
    .lookupFunction<Int Function(Window, Int, Int, Int), int Function(Window, int, int, int)>('webview_set_size');
final bind = webview.lookupFunction<
    Int Function(Window, Pointer<Uint8>, Pointer<NativeFunction<NativeCallback>>, Window),
    int Function(Window, Pointer<Uint8>, Pointer<NativeFunction<NativeCallback>>, Window)>('webview_bind');
typedef NativeSetText = Int Function(Window, Pointer<Uint8>);
typedef SetText = int Function(Window, Pointer<Uint8>);
final setTitle = webview.lookupFunction<NativeSetText, SetText>('webview_set_title');
final init = webview.lookupFunction<NativeSetText, SetText>('webview_init');
final setHtml = webview.lookupFunction<NativeSetText, SetText>('webview_set_html');

final c = Platform.isWindows ? DynamicLibrary.open('msvcrt.dll') : DynamicLibrary.process();
final malloc = c.lookupFunction<Pointer<Uint8> Function(Size), Pointer<Uint8> Function(int)>('malloc');

// A copy of a text as C wants it: UTF-8 with a zero at the end. It stays until the program ends.
Pointer<Uint8> cText(String text) {
  final bytes = utf8.encode(text);
  final copy = malloc(bytes.length + 1);
  copy.asTypedList(bytes.length + 1).setAll(0, [...bytes, 0]);
  return copy;
}

String dartText(Pointer<Uint8> text) {
  var length = 0;
  while (text[length] != 0) {
    length++;
  }
  return utf8.decode(text.asTypedList(length));
}

// The page's arguments arrive as a JSON list.
void printLine(Pointer<Uint8> id, Pointer<Uint8> arguments, Window unused) {
  print(jsonDecode(dartText(arguments))[0]);
}

void submit(Pointer<Uint8> id, Pointer<Uint8> arguments, Window window) {
  print('You chose : ${jsonDecode(dartText(arguments))[0]}');
  terminate(window);
}

void main() {
  final html = File('rsc/index.html').readAsStringSync();
  final window = create(0, nullptr);
  if (window == nullptr) {
    print('Window not created');
    exit(1);
  }
  final lineCallback = NativeCallable<NativeCallback>.isolateLocal(printLine);
  final callback = NativeCallable<NativeCallback>.isolateLocal(submit);
  setTitle(window, cText('M E N U'));
  setSize(window, 500, 450, 0);
  bind(window, cText('printLine'), lineCallback.nativeFunction, window);
  bind(window, cText('uiSubmit'), callback.nativeFunction, window);
  init(window, cText("window.addEventListener('DOMContentLoaded', () => { const items = [...document.querySelectorAll('.dropdown-item')]; printLine('Menu items: ' + items.length); items.forEach(item => printLine(item.textContent)); document.getElementById('main-menu-btn').click(); setTimeout(() => { printLine('Menu item invoked: 3'); items[2].click(); }, 1000); });"));
  setHtml(window, cText(html));
  print('Window created: M E N U');
  run(window); // until submit ends it
  destroy(window);
  lineCallback.close();
  callback.close();
  print('Window closed');
}
