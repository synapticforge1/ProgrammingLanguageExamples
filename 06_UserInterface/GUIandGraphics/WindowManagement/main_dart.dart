// Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The page calls runSteps, which does everything once, and then closes the window. The buttons of the page work too.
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
final getWindow = webview.lookupFunction<Window Function(Window), Window Function(Window)>('webview_get_window');
final evaluate = webview.lookupFunction<NativeSetText, SetText>('webview_eval');
// These functions are in window.cc, which verify.ts builds into the library.
final windowVisible = webview.lookupFunction<Int Function(Window), int Function(Window)>('window_visible');
final windowMinimized = webview.lookupFunction<Int Function(Window), int Function(Window)>('window_minimized');
final windowMaximized = webview.lookupFunction<Int Function(Window), int Function(Window)>('window_maximized');
final windowX = webview.lookupFunction<Int Function(Window), int Function(Window)>('window_x');
final windowY = webview.lookupFunction<Int Function(Window), int Function(Window)>('window_y');
final windowWidth = webview.lookupFunction<Int Function(Window), int Function(Window)>('window_width');
final windowHeight = webview.lookupFunction<Int Function(Window), int Function(Window)>('window_height');
final windowExists = webview.lookupFunction<Int Function(Window), int Function(Window)>('window_exists');
final hide = webview.lookupFunction<Void Function(Window), void Function(Window)>('window_hide');
final show = webview.lookupFunction<Void Function(Window), void Function(Window)>('window_show');
final minimize = webview.lookupFunction<Void Function(Window), void Function(Window)>('window_minimize');
final maximize = webview.lookupFunction<Void Function(Window), void Function(Window)>('window_maximize');
final restore = webview.lookupFunction<Void Function(Window), void Function(Window)>('window_restore');
final move = webview.lookupFunction<Void Function(Window, Int, Int), void Function(Window, int, int)>('window_move');
final resize = webview.lookupFunction<Void Function(Window, Int, Int), void Function(Window, int, int)>('window_resize');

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

// Does each thing once and prints what the system then reports.
void runSteps(Pointer<Uint8> id, Pointer<Uint8> arguments, Window window) {
  final handle = getWindow(window);
  hide(handle);
  print('Window hidden: visible=${windowVisible(handle) != 0}');
  show(handle);
  print('Window shown: visible=${windowVisible(handle) != 0}');
  minimize(handle);
  print('Window minimized: minimized=${windowMinimized(handle) != 0}');
  restore(handle);
  print('Window restored: minimized=${windowMinimized(handle) != 0} maximized=${windowMaximized(handle) != 0}');
  maximize(handle);
  print('Window maximized: maximized=${windowMaximized(handle) != 0}');
  restore(handle);
  print('Window restored: minimized=${windowMinimized(handle) != 0} maximized=${windowMaximized(handle) != 0}');
  move(handle, 100, 80);
  print('Window moved: x=${windowX(handle)} y=${windowY(handle)}');
  resize(handle, 640, 480);
  print('Window resized: width=${windowWidth(handle)} height=${windowHeight(handle)}');
  evaluate(window, cText('setTimeout(uiTerminate, 1000)'));
}

// The three buttons of the page.
void uiMaximize(Pointer<Uint8> id, Pointer<Uint8> arguments, Window window) {
  final handle = getWindow(window);
  windowMaximized(handle) != 0 ? restore(handle) : maximize(handle);
}

void uiMinimize(Pointer<Uint8> id, Pointer<Uint8> arguments, Window window) {
  minimize(getWindow(window));
}

void uiTerminate(Pointer<Uint8> id, Pointer<Uint8> arguments, Window window) {
  terminate(window);
}

void main() {
  final html = File('rsc/index.html').readAsStringSync();
  final window = create(0, nullptr);
  if (window == nullptr) {
    print('Window not created');
    exit(1);
  }
  final callbacks = {
    'runSteps': NativeCallable<NativeCallback>.isolateLocal(runSteps),
    'uiMaximize': NativeCallable<NativeCallback>.isolateLocal(uiMaximize),
    'uiMinimize': NativeCallable<NativeCallback>.isolateLocal(uiMinimize),
    'uiTerminate': NativeCallable<NativeCallback>.isolateLocal(uiTerminate),
  };
  setTitle(window, cText('Universal Window Manager'));
  setSize(window, 800, 600, 0);
  callbacks.forEach((name, callback) => bind(window, cText(name), callback.nativeFunction, window));
  init(window, cText("window.addEventListener('DOMContentLoaded', () => setTimeout(runSteps, 500));"));
  setHtml(window, cText(html));
  print('Window created: Universal Window Manager');
  final handle = getWindow(window);
  run(window); // until uiTerminate ends it
  destroy(window);
  for (final callback in callbacks.values) {
    callback.close();
  }
  print('Window closed: exists=${windowExists(handle) != 0}');
}
