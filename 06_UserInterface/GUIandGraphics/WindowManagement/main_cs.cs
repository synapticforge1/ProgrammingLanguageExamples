// Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
// Transliterated from main_c.c (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Win32 API through P/Invoke, on the predefined STATIC window class; D67: the window closes itself after a second.
using System;
using System.Runtime.InteropServices;
using System.Threading;

const uint WS_OVERLAPPEDWINDOW = 0x00CF0000;
const int SW_HIDE = 0, SW_MAXIMIZE = 3, SW_SHOW = 5, SW_MINIMIZE = 6, SW_RESTORE = 9;

static string Tf(bool b) => b ? "true" : "false";

static void Pump()
{
    while (Native.PeekMessageW(out var msg, IntPtr.Zero, 0, 0, 1))
    {
        Native.TranslateMessage(ref msg);
        Native.DispatchMessageW(ref msg);
    }
}

IntPtr hwnd = Native.CreateWindowExW(0, "STATIC", "Universal Window Manager", WS_OVERLAPPEDWINDOW, 0, 0, 400, 300, IntPtr.Zero, IntPtr.Zero, IntPtr.Zero, IntPtr.Zero);
if (hwnd == IntPtr.Zero)
{
    Console.WriteLine("Window creation failed");
    return;
}
Native.ShowWindow(hwnd, SW_SHOW);
Native.UpdateWindow(hwnd);
Pump();
Console.WriteLine("Window created: Universal Window Manager");

Native.ShowWindow(hwnd, SW_HIDE);
Console.WriteLine($"Window hidden: visible={Tf(Native.IsWindowVisible(hwnd))}");

Native.ShowWindow(hwnd, SW_SHOW);
Console.WriteLine($"Window shown: visible={Tf(Native.IsWindowVisible(hwnd))}");

Native.ShowWindow(hwnd, SW_MINIMIZE);
Console.WriteLine($"Window minimized: minimized={Tf(Native.IsIconic(hwnd))}");

Native.ShowWindow(hwnd, SW_RESTORE);
Console.WriteLine($"Window restored: minimized={Tf(Native.IsIconic(hwnd))} maximized={Tf(Native.IsZoomed(hwnd))}");

Native.ShowWindow(hwnd, SW_MAXIMIZE);
Console.WriteLine($"Window maximized: maximized={Tf(Native.IsZoomed(hwnd))}");

Native.ShowWindow(hwnd, SW_RESTORE);
Console.WriteLine($"Window restored: minimized={Tf(Native.IsIconic(hwnd))} maximized={Tf(Native.IsZoomed(hwnd))}");

Native.MoveWindow(hwnd, 100, 80, 400, 300, true);
Native.GetWindowRect(hwnd, out var r);
Console.WriteLine($"Window moved: x={r.Left} y={r.Top}");

Native.MoveWindow(hwnd, 100, 80, 640, 480, true);
Native.GetWindowRect(hwnd, out r);
Console.WriteLine($"Window resized: width={r.Right - r.Left} height={r.Bottom - r.Top}");

Pump();
Thread.Sleep(1000);

Native.DestroyWindow(hwnd);
Pump();
Console.WriteLine($"Window closed: exists={Tf(Native.IsWindow(hwnd))}");

[StructLayout(LayoutKind.Sequential)]
struct Rect { public int Left, Top, Right, Bottom; }

[StructLayout(LayoutKind.Sequential)]
struct Msg { public IntPtr Hwnd; public uint Message; public UIntPtr WParam; public IntPtr LParam; public uint Time; public int PtX, PtY; }

static class Native
{
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    public static extern IntPtr CreateWindowExW(uint ex, string cls, string title, uint style, int x, int y, int w, int h, IntPtr parent, IntPtr menu, IntPtr inst, IntPtr param);
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr hwnd, int cmd);
    [DllImport("user32.dll")] public static extern bool UpdateWindow(IntPtr hwnd);
    [DllImport("user32.dll")] public static extern bool MoveWindow(IntPtr hwnd, int x, int y, int w, int h, bool repaint);
    [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr hwnd, out Rect r);
    [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr hwnd);
    [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr hwnd);
    [DllImport("user32.dll")] public static extern bool IsZoomed(IntPtr hwnd);
    [DllImport("user32.dll")] public static extern bool IsWindow(IntPtr hwnd);
    [DllImport("user32.dll")] public static extern bool DestroyWindow(IntPtr hwnd);
    [DllImport("user32.dll")] public static extern bool PeekMessageW(out Msg msg, IntPtr hwnd, uint min, uint max, uint remove);
    [DllImport("user32.dll")] public static extern bool TranslateMessage(ref Msg msg);
    [DllImport("user32.dll")] public static extern IntPtr DispatchMessageW(ref Msg msg);
}
