/* Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation */
/* Written for this collection from the task description (the Rosetta Code C solutions need SDL, GTK or GLUT, which this toolchain lacks; D67: a real window through the Win32 API). Task text: GFDL 1.3. See ATTRIBUTION.md. */
#include <stdio.h>
#include <windows.h>

int main(void)
{
  /* STATIC is a system window class; DefWindowProc answers WM_CLOSE by destroying the window. */
  HWND win = CreateWindowExW(0, L"STATIC", L"Hello", WS_OVERLAPPEDWINDOW | WS_VISIBLE,
                             100, 100, 400, 300, NULL, NULL, GetModuleHandleW(NULL), NULL);
  if (!win) { printf("Window not created\n"); return 0; }
  wchar_t title[64];
  GetWindowTextW(win, title, 64);
  printf("Window created: %ls\n", title);
  fflush(stdout);

  /* keep the window open for about a second, handling its messages */
  ULONGLONG end = GetTickCount64() + 1000;
  MSG msg;
  while (GetTickCount64() < end) {
    while (PeekMessageW(&msg, NULL, 0, 0, PM_REMOVE)) { TranslateMessage(&msg); DispatchMessageW(&msg); }
    Sleep(10);
  }

  SendMessageW(win, WM_CLOSE, 0, 0);   /* the request to close */
  printf("%s\n", IsWindow(win) ? "Window still open" : "Window closed");
  return 0;
}
