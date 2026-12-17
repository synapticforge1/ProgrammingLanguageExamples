// Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
// Written for this collection from the task description (the Rosetta Code D solutions need fltk4d, Derelict SDL or qd, which this toolchain lacks; D67: a real window through the Win32 API with core.sys.windows). Task text: GFDL 1.3. See ATTRIBUTION.md.
import core.sys.windows.windows;
import core.thread : Thread;
import core.time : msecs;
import std.datetime.stopwatch : StopWatch, AutoStart;
import std.stdio : stdout, writeln;
import std.utf : toUTF8, toUTF16z;

void main()
{
    // STATIC is a system window class; DefWindowProc answers WM_CLOSE by destroying the window.
    HWND win = CreateWindowExW(0, "STATIC".toUTF16z, "Hello".toUTF16z, WS_OVERLAPPEDWINDOW | WS_VISIBLE,
                               100, 100, 400, 300, null, null, null, null);
    if (win is null)
    {
        writeln("Window not created");
        return;
    }
    wchar[64] title;
    int n = GetWindowTextW(win, title.ptr, 64);
    writeln("Window created: ", title[0 .. n].toUTF8);
    stdout.flush();

    // keep the window open for about a second, handling its messages
    auto sw = StopWatch(AutoStart.yes);
    MSG msg;
    while (sw.peek < 1000.msecs)
    {
        while (PeekMessageW(&msg, null, 0, 0, PM_REMOVE))
        {
            TranslateMessage(&msg);
            DispatchMessageW(&msg);
        }
        Thread.sleep(10.msecs);
    }

    SendMessageW(win, WM_CLOSE, 0, 0);   // the request to close
    writeln(IsWindow(win) ? "Window still open" : "Window closed");
}
