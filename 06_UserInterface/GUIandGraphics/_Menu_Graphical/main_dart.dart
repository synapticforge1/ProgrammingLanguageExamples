// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The script below does what a user would: it opens the menu and clicks item 3. The page then calls uiSubmit, which ends the program.
// Note (Mac): a Mac opens windows only on a program's first thread, and Dart never runs there. So the window is in a small program of its
// own (ThirdParty/webview/host.cc, D101), and this one sends it commands and gets the calls of the page.
import 'dart:convert';
import 'dart:io';

/// The window, in the helper program. Texts go as their length in bytes, a line end and the bytes.
class Webview {
  final Process _host;
  final _functions = <String, void Function(List<dynamic>)>{};

  Webview._(this._host);

  static Future<Webview> open() async {
    final path = Platform.environment['EXAMPLE_WEBVIEW_HOST'];
    if (path == null) {
      print('The window needs a helper program, which verify.ts builds. In the top folder of the project, run:');
      print('  bun scripts/verify.ts --run 06_UserInterface/GUIandGraphics/_Menu_Graphical/main_dart.dart');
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
  void size(int width, int height) => _host.stdin.writeln('size $width $height');
  void terminate() => _host.stdin.writeln('terminate');
  void bind(String name, void Function(List<dynamic>) function) {
    _functions[name] = function;
    _send('bind', name);
  }

  /// Calls [ready] when the window exists, and the bound functions when the page does; ends when the window is closed.
  Future<void> run(void Function() ready) async {
    await for (final line in _host.stdout.transform(utf8.decoder).transform(const LineSplitter())) {
      final [what, ...rest] = line.split(' ');
      if (what == 'ready') ready();
      if (what == 'call') _functions[rest.first]!(jsonDecode(rest.skip(1).join(' ')));
      if (what == 'closed') return;
    }
    print('Window not created');
    exit(1);
  }
}

Future<void> main() async {
  final html = File('rsc/index.html').readAsStringSync();
  final window = await Webview.open();
  window.title = 'M E N U';
  window.size(500, 450);
  window.bind('printLine', (arguments) => print(arguments[0]));
  window.bind('uiSubmit', (arguments) {
    print('You chose : ${arguments[0]}');
    window.terminate();
  });
  window.init("window.addEventListener('DOMContentLoaded', () => { const items = [...document.querySelectorAll('.dropdown-item')]; printLine('Menu items: ' + items.length); items.forEach(item => printLine(item.textContent)); document.getElementById('main-menu-btn').click(); setTimeout(() => { printLine('Menu item invoked: 3'); items[2].click(); }, 1000); });");
  window.html = html;
  await window.run(() => print('Window created: M E N U'));
  print('Window closed');
}
