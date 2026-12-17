// Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
// Written for this collection from the task description (the Rosetta Code C++ solutions need Qt or gtkmm, which this toolchain lacks; D67: a real window through the Win32 API). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <cstdio>
#include <windows.h>

int main()
{
  // STATIC is a system window class; DefWindowProc answers WM_CLOSE by destroying the window.
  HWND win = CreateWindowExW(0, L"STATIC", L"Hello", WS_OVERLAPPEDWINDOW | WS_VISIBLE,
                             100, 100, 400, 300, nullptr, nullptr, GetModuleHandleW(nullptr), nullptr);
  if (!win) { std::printf("Window not created\n"); return 0; }
  wchar_t title[64];
  GetWindowTextW(win, title, 64);
  std::printf("Window created: %ls\n", title);
  std::fflush(stdout);

  // keep the window open for about a second, handling its messages
  ULONGLONG end = GetTickCount64() + 1000;
  MSG msg;
  while (GetTickCount64() < end) {
    while (PeekMessageW(&msg, nullptr, 0, 0, PM_REMOVE)) { TranslateMessage(&msg); DispatchMessageW(&msg); }
    Sleep(10);
  }

  SendMessageW(win, WM_CLOSE, 0, 0);   // the request to close
  std::printf("%s\n", IsWindow(win) ? "Window still open" : "Window closed");
  return 0;
}
