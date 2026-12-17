// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Written for this collection from the task description (D67: a real Win32 window through extern(Windows); the Rosetta Code Menu solutions are console menus). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;
import std.conv : to;
import std.utf : toUTF16z, toUTF8;

pragma(lib, "user32");

alias HWND = void*;
struct MSG { HWND hwnd; uint message; ulong wParam; long lParam; uint time; int x, y; }

extern (Windows) nothrow @nogc {
    HWND CreateWindowExW(uint, const(wchar)*, const(wchar)*, uint, int, int, int, int, void*, void*, void*, void*);
    void* CreateMenu();
    void* CreatePopupMenu();
    int AppendMenuW(void*, uint, ulong, const(wchar)*);
    int SetMenu(HWND, void*);
    int GetMenuItemCount(void*);
    int GetMenuStringW(void*, uint, wchar*, int, uint);
    int ShowWindow(HWND, int);
    int PostMessageW(HWND, uint, ulong, long);
    int PeekMessageW(MSG*, HWND, uint, uint, uint);
    int DestroyWindow(HWND);
    int IsWindow(HWND);
    void Sleep(uint);
}

string menuString(void* popup, uint id) {
    wchar[64] buf;
    int n = GetMenuStringW(popup, id, buf.ptr, 64, 0);
    return buf[0 .. n].toUTF8();
}

void main() {
    string[] labels = ["1: fee fie", "2: huff and puff", "3: mirror mirror", "4: tick tock", "5: Exit"];
    HWND hwnd = CreateWindowExW(0, "STATIC".toUTF16z, "M E N U".toUTF16z, 0x10CF0000, 100, 100, 500, 450, null, null, null, null);
    void* bar = CreateMenu();
    void* popup = CreatePopupMenu();
    foreach (i, l; labels) AppendMenuW(popup, 0, i + 1, l.toUTF16z);
    AppendMenuW(bar, 0x10, cast(ulong) popup, "M E N U".toUTF16z);
    SetMenu(hwnd, bar);
    ShowWindow(hwnd, 5);
    writeln("Window created: M E N U");

    writeln("Menu items: ", GetMenuItemCount(popup));
    foreach (i; 1 .. 6) writeln(menuString(popup, i));

    // choose item 3 as the user would: the menu sends WM_COMMAND with the item id
    PostMessageW(hwnd, 0x0111, 3, 0);
    MSG msg;
    while (true) {
        if (PeekMessageW(&msg, null, 0, 0, 1) != 0 && msg.message == 0x0111) break;
    }
    string text = menuString(popup, cast(uint) msg.wParam);
    writeln("Menu item invoked: ", msg.wParam);
    writeln("You chose : ", text[3 .. $]);

    Sleep(1000);
    DestroyWindow(hwnd);
    writeln(IsWindow(hwnd) ? "Window open" : "Window closed");
}
