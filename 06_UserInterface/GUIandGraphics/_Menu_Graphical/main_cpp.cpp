// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Written for this collection from the task description (D67: a real Win32 window and menu bar; the Rosetta Code Menu solutions are console menus). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <windows.h>
#include <cstdio>
#include <string>

#pragma comment(lib, "user32")

int main() {
    const wchar_t *labels[] = { L"1: fee fie", L"2: huff and puff", L"3: mirror mirror", L"4: tick tock", L"5: Exit" };
    HWND hwnd = CreateWindowExW(0, L"STATIC", L"M E N U", WS_OVERLAPPEDWINDOW | WS_VISIBLE,
                                100, 100, 500, 450, nullptr, nullptr, nullptr, nullptr);
    HMENU bar = CreateMenu(), popup = CreatePopupMenu();
    for (int i = 0; i < 5; i++) AppendMenuW(popup, MF_STRING, i + 1, labels[i]);
    AppendMenuW(bar, MF_POPUP, reinterpret_cast<UINT_PTR>(popup), L"M E N U");
    SetMenu(hwnd, bar);
    ShowWindow(hwnd, SW_SHOW);
    std::printf("Window created: M E N U\n");

    std::printf("Menu items: %d\n", GetMenuItemCount(popup));
    for (int i = 1; i <= 5; i++) {
        wchar_t text[64];
        GetMenuStringW(popup, i, text, 64, MF_BYCOMMAND);
        std::printf("%ls\n", text);
    }

    // choose item 3 as the user would: the menu sends WM_COMMAND with the item id
    PostMessageW(hwnd, WM_COMMAND, 3, 0);
    MSG msg;
    for (;;) {
        if (PeekMessageW(&msg, nullptr, 0, 0, PM_REMOVE) && msg.message == WM_COMMAND) break;
    }
    wchar_t text[64];
    GetMenuStringW(popup, static_cast<UINT>(msg.wParam), text, 64, MF_BYCOMMAND);
    std::printf("Menu item invoked: %d\n", static_cast<int>(msg.wParam));
    std::printf("You chose : %ls\n", text + 3);

    Sleep(1000);
    DestroyWindow(hwnd);
    std::printf(IsWindow(hwnd) ? "Window open\n" : "Window closed\n");
    return 0;
}
