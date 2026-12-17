// Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
// Transliterated from main_c.c (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Win32 controls through druntime's windows bindings (D67); the program fills the fields itself, reads them back
// and closes the window after about one second.
import core.sys.windows.windows;
import std.stdio;
import std.conv : to;
import std.utf : toUTF16z, toUTF8;
pragma(lib, "user32");

HWND make(DWORD style, string cls, string text, int x, int y, int w, int h, HWND parent)
{
    return CreateWindowExW(0, cls.toUTF16z, text.toUTF16z, style, x, y, w, h, parent, null, null, null);
}

string readBack(HWND h)
{
    wchar[256] buf;
    int n = GetWindowTextW(h, buf.ptr, 256);
    return buf[0 .. n].toUTF8;
}

void main()
{
    const DWORD child = WS_CHILD | WS_VISIBLE;
    HWND win = make(WS_OVERLAPPEDWINDOW | WS_VISIBLE, "STATIC", "Insert values", 100, 100, 360, 180, null);
    make(child, "STATIC", "Insert a string", 10, 14, 110, 22, win);
    HWND entry = make(child | WS_BORDER | ES_AUTOHSCROLL, "EDIT", "", 130, 10, 200, 24, win);
    make(child, "STATIC", "Insert 75000", 10, 50, 110, 22, win);
    HWND spin = make(child | WS_BORDER | ES_NUMBER, "EDIT", "", 130, 46, 200, 24, win);
    make(child, "BUTTON", "Ok", 130, 86, 80, 28, win);
    writeln("Window created");

    // The program fills the controls itself (no human at the keyboard).
    SetWindowTextW(entry, "Hello, World"w.ptr);
    SetWindowTextW(spin, "75000"w.ptr);
    ShowWindow(win, SW_SHOW);

    // Keep the window on screen and serviced for about one second.
    uint start = GetTickCount();
    while (GetTickCount() - start < 1000)
    {
        MSG msg;
        while (PeekMessageW(&msg, null, 0, 0, PM_REMOVE))
        {
            TranslateMessage(&msg);
            DispatchMessageW(&msg);
        }
        MsgWaitForMultipleObjects(0, null, FALSE, 20, QS_ALLINPUT);
    }

    // Read the controls back.
    writeln("String entered: ", readBack(entry));
    writeln("Integer entered: ", readBack(spin).to!int);

    DestroyWindow(win);
    writeln("Window closed");
}
