// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Written for this collection from the task description (D67: a real Win32 window through P/Invoke; the Rosetta Code Menu solutions are console menus). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Runtime.InteropServices;
using System.Text;

Console.OutputEncoding = new UTF8Encoding(false);
string[] labels = { "1: fee fie", "2: huff and puff", "3: mirror mirror", "4: tick tock", "5: Exit" };
IntPtr hwnd = Win.CreateWindowExW(0, "STATIC", "M E N U", 0x10CF0000, 100, 100, 500, 450, IntPtr.Zero, IntPtr.Zero, IntPtr.Zero, IntPtr.Zero);
IntPtr bar = Win.CreateMenu(), popup = Win.CreatePopupMenu();
for (int i = 0; i < 5; i++) Win.AppendMenuW(popup, 0, (UIntPtr)(i + 1), labels[i]);
Win.AppendMenuW(bar, 0x10, (UIntPtr)(ulong)popup, "M E N U");
Win.SetMenu(hwnd, bar);
Win.ShowWindow(hwnd, 5);
Console.WriteLine("Window created: M E N U");

Console.WriteLine($"Menu items: {Win.GetMenuItemCount(popup)}");
for (uint i = 1; i <= 5; i++) Console.WriteLine(MenuString(popup, i));

// choose item 3 as the user would: the menu sends WM_COMMAND with the item id
Win.PostMessageW(hwnd, 0x0111, (UIntPtr)3, IntPtr.Zero);
Win.MSG msg;
while (true)
{
    if (Win.PeekMessageW(out msg, IntPtr.Zero, 0, 0, 1) && msg.message == 0x0111) break;
}
string text = MenuString(popup, (uint)msg.wParam);
Console.WriteLine($"Menu item invoked: {(uint)msg.wParam}");
Console.WriteLine($"You chose : {text.Substring(3)}");

Win.Sleep(1000);
Win.DestroyWindow(hwnd);
Console.WriteLine(Win.IsWindow(hwnd) ? "Window open" : "Window closed");

static string MenuString(IntPtr popup, uint id)
{
    var sb = new StringBuilder(64);
    Win.GetMenuStringW(popup, id, sb, 64, 0);
    return sb.ToString();
}

static class Win
{
    [StructLayout(LayoutKind.Sequential)]
    public struct MSG { public IntPtr hwnd; public uint message; public UIntPtr wParam; public IntPtr lParam; public uint time; public int x, y; }

    [DllImport("user32", CharSet = CharSet.Unicode)] public static extern IntPtr CreateWindowExW(uint ex, string cls, string name, uint style, int x, int y, int w, int h, IntPtr parent, IntPtr menu, IntPtr inst, IntPtr param);
    [DllImport("user32")] public static extern IntPtr CreateMenu();
    [DllImport("user32")] public static extern IntPtr CreatePopupMenu();
    [DllImport("user32", CharSet = CharSet.Unicode)] public static extern bool AppendMenuW(IntPtr menu, uint flags, UIntPtr id, string text);
    [DllImport("user32")] public static extern bool SetMenu(IntPtr hwnd, IntPtr menu);
    [DllImport("user32")] public static extern int GetMenuItemCount(IntPtr menu);
    [DllImport("user32", CharSet = CharSet.Unicode)] public static extern int GetMenuStringW(IntPtr menu, uint id, StringBuilder text, int max, uint flags);
    [DllImport("user32")] public static extern bool ShowWindow(IntPtr hwnd, int cmd);
    [DllImport("user32")] public static extern bool PostMessageW(IntPtr hwnd, uint msg, UIntPtr w, IntPtr l);
    [DllImport("user32")] public static extern bool PeekMessageW(out MSG msg, IntPtr hwnd, uint min, uint max, uint remove);
    [DllImport("user32")] public static extern bool DestroyWindow(IntPtr hwnd);
    [DllImport("user32")] public static extern bool IsWindow(IntPtr hwnd);
    [DllImport("kernel32")] public static extern void Sleep(uint ms);
}
