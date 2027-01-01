// Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The page calls runSteps, which does everything once, and then closes the window. The buttons of the page work too.
// Note (Mac): a Mac opens windows only on a program's first thread, and Dart never runs there. So the window is in a small program of its
// own (ThirdParty/webview/host.cc, D101), and this one sends it commands and gets the calls of the page.
import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';

/// The window, in the helper program. Texts go as their length in bytes, a line end and the bytes.
class Webview {
  final Process _host;
  final _functions = <String, void Function(List<dynamic>)>{};
  final _answers = Queue<Completer<int>>();

  Webview._(this._host);

  static Future<Webview> open() async {
    final path = Platform.environment['EXAMPLE_WEBVIEW_HOST'];
    if (path == null) {
      print('The window needs a helper program, which verify.ts builds. In the top folder of the project, run:');
      print('  bun scripts/verify.ts --run 06_UserInterface/GUIandGraphics/WindowManagement/main_dart.dart');
      exit(1);
    }
    final host = await Process.start(path, []);
    stderr.addStream(host.stderr);
    return Webview._(host);
  }

  void _send(String command, String text) {
    final bytes = utf8.encode(text);
    _host.stdin.write('$command ${bytes.length}\n');
    _host.stdin.add(bytes);
  }

  set title(String text) => _send('title', text);
  set html(String text) => _send('html', text);
  void init(String script) => _send('init', script);
  void eval(String script) => _send('eval', script);
  void size(int width, int height) => _host.stdin.writeln('size $width $height');
  void terminate() => _host.stdin.writeln('terminate');
  void bind(String name, void Function(List<dynamic>) function) {
    _functions[name] = function;
    _send('bind', name);
  }

  /// An action on the window, such as 'hide' or 'move 100 80', or a question, such as 'width'.
  Future<int> window(String action) {
    _host.stdin.writeln('window $action');
    _answers.add(Completer<int>());
    return _answers.last.future;
  }

  Future<bool> isTrue(String question) async => await window(question) != 0;

  /// Calls [ready] when the window exists, and the bound functions when the page does; ends when the window is closed.
  Future<bool> run(void Function() ready) async {
    await for (final line in _host.stdout.transform(utf8.decoder).transform(const LineSplitter())) {
      final [what, ...rest] = line.split(' ');
      if (what == 'ready') ready();
      if (what == 'call') _functions[rest.first]!(jsonDecode(rest.skip(1).join(' ')));
      if (what == 'value') _answers.removeFirst().complete(int.parse(rest.first));
      if (what == 'closed') return rest.first != '0';
    }
    print('Window not created');
    exit(1);
  }
}

/// Does each thing once and prints what the system then reports.
Future<void> runSteps(Webview w) async {
  await w.window('hide');
  print('Window hidden: visible=${await w.isTrue('visible')}');
  await w.window('show');
  print('Window shown: visible=${await w.isTrue('visible')}');
  await w.window('minimize');
  print('Window minimized: minimized=${await w.isTrue('minimized')}');
  await w.window('restore');
  print('Window restored: minimized=${await w.isTrue('minimized')} maximized=${await w.isTrue('maximized')}');
  await w.window('maximize');
  print('Window maximized: maximized=${await w.isTrue('maximized')}');
  await w.window('restore');
  print('Window restored: minimized=${await w.isTrue('minimized')} maximized=${await w.isTrue('maximized')}');
  await w.window('move 100 80');
  print('Window moved: x=${await w.window('x')} y=${await w.window('y')}');
  await w.window('resize 640 480');
  print('Window resized: width=${await w.window('width')} height=${await w.window('height')}');
  w.eval('setTimeout(uiTerminate, 1000)');
}

Future<void> main() async {
  final html = File('rsc/index.html').readAsStringSync();
  final window = await Webview.open();
  window.title = 'Universal Window Manager';
  window.size(800, 600);
  window.bind('runSteps', (_) => runSteps(window));
  // The three buttons of the page.
  window.bind('uiMaximize', (_) async => window.window(await window.isTrue('maximized') ? 'restore' : 'maximize'));
  window.bind('uiMinimize', (_) => window.window('minimize'));
  window.bind('uiTerminate', (_) => window.terminate());
  window.init("window.addEventListener('DOMContentLoaded', () => setTimeout(runSteps, 500));");
  window.html = html;
  final exists = await window.run(() => print('Window created: Universal Window Manager'));
  print('Window closed: exists=$exists');
}
