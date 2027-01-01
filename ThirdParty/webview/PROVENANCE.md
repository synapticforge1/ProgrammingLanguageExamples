# Where these files come from

They are copies, unchanged but for the line ends of `WebView2.h`, so that verify can build the library without downloading anything (D100).

| File | Source | Version | Licence |
| --- | --- | --- | --- |
| `webview.h` | <https://github.com/webview/webview>, `core/include/webview/webview.h` | 0.12.0 (commit `3ab4b5d7`) | MIT, `LICENSE` |
| `webview2/EventToken.h` | the same, `compatibility/mingw/include/EventToken.h` | 0.12.0 | MIT, `LICENSE` |
| `webview2/WebView2.h` | <https://www.nuget.org/packages/Microsoft.Web.WebView2>, `build/native/include/WebView2.h` | 1.0.1150.38 | BSD style, `webview2/LICENSE` |

Written here: `webview.cc`, two lines that build the header as a library, and `host.cc`, a helper program that holds the window for
languages that cannot open one themselves (Dart, D101).

What a system needs: Windows the WebView2 runtime (part of Windows 11); a Mac nothing; Linux GTK 3 and WebKitGTK 4.1
(Ubuntu: `apt install libgtk-3-dev libwebkit2gtk-4.1-dev pkg-config`).
