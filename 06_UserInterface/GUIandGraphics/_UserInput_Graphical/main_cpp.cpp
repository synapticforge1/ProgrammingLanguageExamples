// Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
// Adapted from the Rosetta Code C++ solution (GFDL 1.3), updated for Windows (D67: Win32 controls instead of Qt). See ATTRIBUTION.md.
// The RC class EntryWidget (a string label and field, a number label and field) becomes a Win32 window with the same
// controls. The program fills the fields itself, reads them back, prints what it read and closes after about one second.
#include <windows.h>
#include <cstdio>
#include <cstdlib>
#pragma comment(lib, "user32")

class EntryWidget {
public:
  HWND win, stringinput, numberinput;

  EntryWidget() {
    const DWORD child = WS_CHILD | WS_VISIBLE;
    win = make(WS_OVERLAPPEDWINDOW | WS_VISIBLE, L"STATIC", L"Insert values", 100, 100, 360, 180, nullptr);
    make(child, L"STATIC", L"Enter a string!", 10, 14, 110, 22, win);
    stringinput = make(child | WS_BORDER | ES_AUTOHSCROLL, L"EDIT", L"", 130, 10, 200, 24, win);
    make(child, L"STATIC", L"Enter a number!", 10, 50, 110, 22, win);
    numberinput = make(child | WS_BORDER | ES_NUMBER, L"EDIT", L"0", 130, 46, 200, 24, win);
  }

private:
  static HWND make(DWORD style, const wchar_t *cls, const wchar_t *text, int x, int y, int w, int h, HWND parent) {
    return CreateWindowExW(0, cls, text, style, x, y, w, h, parent, nullptr, nullptr, nullptr);
  }
};

int main() {
  EntryWidget theWidget;
  std::printf("Window created\n");

  // The program fills the controls itself (no human at the keyboard).
  SetWindowTextW(theWidget.stringinput, L"Hello, World");
  SetWindowTextW(theWidget.numberinput, L"75000");
  ShowWindow(theWidget.win, SW_SHOW);

  // Keep the window on screen and serviced for about one second.
  ULONGLONG end = GetTickCount64() + 1000;
  while (GetTickCount64() < end) {
    MSG msg;
    while (PeekMessageW(&msg, nullptr, 0, 0, PM_REMOVE)) { TranslateMessage(&msg); DispatchMessageW(&msg); }
    MsgWaitForMultipleObjects(0, nullptr, FALSE, 20, QS_ALLINPUT);
  }

  // Read the controls back.
  wchar_t c[256], n[64];
  GetWindowTextW(theWidget.stringinput, c, 256);
  GetWindowTextW(theWidget.numberinput, n, 64);
  std::printf("String entered: %ls\n", c);
  std::printf("Integer entered: %d\n", _wtoi(n));

  DestroyWindow(theWidget.win);
  std::printf("Window closed\n");
  std::fflush(stdout);
  return 0;
}
