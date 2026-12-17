// Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
// Adapted from the Rosetta Code C solution (GFDL 1.3), updated for Windows (D67: Win32 controls instead of GTK). See ATTRIBUTION.md.
// The window, its two labels, two entry fields and OK button follow the RC layout. The program fills the fields
// itself, reads them back, prints what it read and closes the window after about one second.
#include <windows.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#pragma comment(lib, "user32")

static HWND make(DWORD style, const wchar_t *cls, const wchar_t *text, int x, int y, int w, int h, HWND parent)
{
  return CreateWindowExW(0, cls, text, style, x, y, w, h, parent, NULL, NULL, NULL);
}

int main(void)
{
  const DWORD child = WS_CHILD | WS_VISIBLE;
  HWND win = make(WS_OVERLAPPEDWINDOW | WS_VISIBLE, L"STATIC", L"Insert values", 100, 100, 360, 180, NULL);
  make(child, L"STATIC", L"Insert a string", 10, 14, 110, 22, win);
  HWND entry = make(child | WS_BORDER | ES_AUTOHSCROLL, L"EDIT", L"", 130, 10, 200, 24, win);
  make(child, L"STATIC", L"Insert 75000", 10, 50, 110, 22, win);
  HWND spin = make(child | WS_BORDER | ES_NUMBER, L"EDIT", L"", 130, 46, 200, 24, win);
  make(child, L"BUTTON", L"Ok", 130, 86, 80, 28, win);
  printf("Window created\n");

  // The program fills the controls itself (no human at the keyboard).
  SetWindowTextW(entry, L"Hello, World");
  SetWindowTextW(spin, L"75000");
  ShowWindow(win, SW_SHOW);

  // Keep the window on screen and serviced for about one second.
  ULONGLONG end = GetTickCount64() + 1000;
  while (GetTickCount64() < end) {
    MSG msg;
    while (PeekMessageW(&msg, NULL, 0, 0, PM_REMOVE)) { TranslateMessage(&msg); DispatchMessageW(&msg); }
    MsgWaitForMultipleObjects(0, NULL, FALSE, 20, QS_ALLINPUT);
  }

  // Read the controls back.
  wchar_t c[256], n[64];
  GetWindowTextW(entry, c, 256);
  GetWindowTextW(spin, n, 64);
  int v = _wtoi(n);
  printf("String entered: %ls\n", c);
  printf("Integer entered: %d\n", v);

  DestroyWindow(win);
  printf("Window closed\n");
  fflush(stdout);
  return 0;
}
