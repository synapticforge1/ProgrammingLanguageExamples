// Rosetta Code: OpenGL - https://rosettacode.org/wiki/OpenGL
// Adapted from the Rosetta Code C# solution (GFDL 1.3), with the OpenTK GameWindow replaced by a Win32 window and WGL through P/Invoke, closing itself after about a second (D67). See ATTRIBUTION.md.
using System;
using System.Runtime.InteropServices;
using System.Threading;

//Create the OpenGL window
IntPtr inst = Win32.GetModuleHandleW(null);
// A window class whose window procedure is the system's default one, so no callback is needed.
IntPtr wc = Marshal.AllocHGlobal(72);
for (int i = 0; i < 72; i += 8) Marshal.WriteInt64(wc, i, 0);
Marshal.WriteIntPtr(wc, 8, Win32.GetProcAddress(Win32.GetModuleHandleW("user32.dll"), "DefWindowProcW"));
Marshal.WriteIntPtr(wc, 24, inst);
IntPtr cls = Marshal.StringToHGlobalUni("GLTriangle");
Marshal.WriteIntPtr(wc, 64, cls);
Win32.RegisterClassW(wc);
int[] rect = { 0, 0, 640, 480 };
Win32.AdjustWindowRect(rect, 0xCF0000, 0);
IntPtr hwnd = Win32.CreateWindowExW(0, "GLTriangle", "Triangle", 0xCF0000 | 0x10000000, 100, 100,
    rect[2] - rect[0], rect[3] - rect[1], IntPtr.Zero, IntPtr.Zero, inst, IntPtr.Zero);
Console.WriteLine("Window created: Triangle");

IntPtr hdc = Win32.GetDC(hwnd);
IntPtr pfd = Marshal.AllocHGlobal(40);
for (int i = 0; i < 40; i += 4) Marshal.WriteInt32(pfd, i, 0);
Marshal.WriteInt16(pfd, 0, 40);
Marshal.WriteInt16(pfd, 2, 1);
Marshal.WriteInt32(pfd, 4, 0x4 | 0x20 | 0x1); // draw to window, support OpenGL, double buffer
Marshal.WriteByte(pfd, 9, 32); // cColorBits
Marshal.WriteByte(pfd, 23, 24); // cDepthBits
Win32.SetPixelFormat(hdc, Win32.ChoosePixelFormat(hdc, pfd), pfd);
IntPtr rc = Win32.wglCreateContext(hdc);
Win32.wglMakeCurrent(hdc, rc);
Console.WriteLine(rc != IntPtr.Zero ? "OpenGL context created" : "OpenGL context failed");

GL.MatrixMode(0x1701);
GL.Viewport(0, 0, 640, 480);
GL.LoadIdentity();
GL.Ortho(-30.0, 30.0, -30.0, 30.0, -30.0, 30.0);
GL.MatrixMode(0x1700);

int[] viewport = new int[4];
int[][] colours = new int[5][];
int[][] points = { new[] { 170, 130 }, new[] { 460, 125 }, new[] { 165, 340 }, new[] { 267, 200 }, new[] { 600, 400 } };
IntPtr msg = Marshal.AllocHGlobal(48);
for (int frame = 0; frame < 60; frame++)
{
    a_RenderFrame();
    if (frame == 0)
    {
        GL.GetIntegerv(0x0BA2, viewport);
        for (int i = 0; i < 5; i++) colours[i] = Pixel(points[i][0], points[i][1]);
    }
    //Swaps the buffers on the window so that what we draw becomes visible
    Win32.SwapBuffers(hdc);
    while (Win32.PeekMessageW(msg, IntPtr.Zero, 0, 0, 1) != 0) Win32.DispatchMessageW(msg);
    Thread.Sleep(16);
}
Console.WriteLine($"Viewport: {viewport[0]} {viewport[1]} {viewport[2]} {viewport[3]}");
Console.WriteLine($"Pixel near red vertex: {Name(colours[0])}");
Console.WriteLine($"Pixel near green vertex: {Name(colours[1])}");
Console.WriteLine($"Pixel near blue vertex: {Name(colours[2])}");
Console.WriteLine($"Pixel at centroid: {Name(colours[3])}");
Console.WriteLine($"Pixel outside triangle: {colours[4][0]} {colours[4][1]} {colours[4][2]}");

Win32.wglMakeCurrent(IntPtr.Zero, IntPtr.Zero);
Win32.wglDeleteContext(rc);
Win32.ReleaseDC(hwnd, hdc);
Win32.DestroyWindow(hwnd);
Console.WriteLine("Window closed");

static void a_RenderFrame()
{
    GL.ClearColor(0.2f, 0.2f, 0.2f, 0f);
    GL.Clear(0x4000 | 0x100);

    GL.ShadeModel(0x1D01);

    GL.LoadIdentity();
    GL.Translate(-15.0f, -15.0f, 0.0f);

    GL.Begin(4);
    GL.Color3(1.0f, 0.0f, 0.0f);
    GL.Vertex2(0.0f, 0.0f);
    GL.Color3(0.0f, 1.0f, 0.0f);
    GL.Vertex2(30f, 0.0f);
    GL.Color3(0.0f, 0.0f, 1.0f);
    GL.Vertex2(0.0f, 30.0f);
    GL.End();
    GL.Flush();
}

// The colour of the pixel at (x, y), counted from the bottom left of the window.
static int[] Pixel(int x, int y)
{
    byte[] p = new byte[4];
    GL.ReadPixels(x, y, 1, 1, 0x1907, 0x1401, p);
    return new int[] { p[0], p[1], p[2] };
}

// The triangle's corners are at pixels (160,120) red, (480,120) green and (160,360) blue.
static string Name(int[] c)
{
    int r = c[0], g = c[1], b = c[2];
    if (r > 192 && g < 64 && b < 64) return "red";
    if (g > 192 && r < 64 && b < 64) return "green";
    if (b > 192 && r < 64 && g < 64) return "blue";
    if (Math.Abs(r - g) <= 4 && Math.Abs(g - b) <= 4 && r > 70 && r < 100) return "grey";
    return "other";
}

// The OpenGL calls, named as in OpenTK's GL class.
static class GL
{
    [DllImport("opengl32.dll")] static extern void glClearColor(float r, float g, float b, float a);
    [DllImport("opengl32.dll")] static extern void glClear(uint mask);
    [DllImport("opengl32.dll")] static extern void glShadeModel(uint mode);
    [DllImport("opengl32.dll")] static extern void glLoadIdentity();
    [DllImport("opengl32.dll")] static extern void glTranslatef(float x, float y, float z);
    [DllImport("opengl32.dll")] static extern void glBegin(uint mode);
    [DllImport("opengl32.dll")] static extern void glEnd();
    [DllImport("opengl32.dll")] static extern void glColor3f(float r, float g, float b);
    [DllImport("opengl32.dll")] static extern void glVertex2f(float x, float y);
    [DllImport("opengl32.dll")] static extern void glFlush();
    [DllImport("opengl32.dll")] static extern void glViewport(int x, int y, int w, int h);
    [DllImport("opengl32.dll")] static extern void glMatrixMode(uint mode);
    [DllImport("opengl32.dll")] static extern void glOrtho(double l, double r, double b, double t, double n, double f);
    [DllImport("opengl32.dll")] static extern void glReadPixels(int x, int y, int w, int h, uint format, uint type, byte[] data);
    [DllImport("opengl32.dll")] static extern void glGetIntegerv(uint name, int[] data);

    public static void ClearColor(float r, float g, float b, float a) => glClearColor(r, g, b, a);
    public static void Clear(uint mask) => glClear(mask);
    public static void ShadeModel(uint mode) => glShadeModel(mode);
    public static void LoadIdentity() => glLoadIdentity();
    public static void Translate(float x, float y, float z) => glTranslatef(x, y, z);
    public static void Begin(uint mode) => glBegin(mode);
    public static void End() => glEnd();
    public static void Color3(float r, float g, float b) => glColor3f(r, g, b);
    public static void Vertex2(float x, float y) => glVertex2f(x, y);
    public static void Flush() => glFlush();
    public static void Viewport(int x, int y, int w, int h) => glViewport(x, y, w, h);
    public static void MatrixMode(uint mode) => glMatrixMode(mode);
    public static void Ortho(double l, double r, double b, double t, double n, double f) => glOrtho(l, r, b, t, n, f);
    public static void ReadPixels(int x, int y, int w, int h, uint format, uint type, byte[] data) => glReadPixels(x, y, w, h, format, type, data);
    public static void GetIntegerv(uint name, int[] data) => glGetIntegerv(name, data);
}

static class Win32
{
    [DllImport("kernel32.dll", CharSet = CharSet.Unicode)] public static extern IntPtr GetModuleHandleW(string name);
    [DllImport("kernel32.dll", CharSet = CharSet.Ansi)] public static extern IntPtr GetProcAddress(IntPtr module, string name);
    [DllImport("user32.dll")] public static extern ushort RegisterClassW(IntPtr wc);
    [DllImport("user32.dll")] public static extern int AdjustWindowRect(int[] rect, uint style, int menu);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    public static extern IntPtr CreateWindowExW(uint ex, string cls, string title, uint style, int x, int y, int w, int h,
        IntPtr parent, IntPtr menu, IntPtr inst, IntPtr param);
    [DllImport("user32.dll")] public static extern IntPtr GetDC(IntPtr hwnd);
    [DllImport("user32.dll")] public static extern int ReleaseDC(IntPtr hwnd, IntPtr hdc);
    [DllImport("user32.dll")] public static extern int DestroyWindow(IntPtr hwnd);
    [DllImport("user32.dll")] public static extern int PeekMessageW(IntPtr msg, IntPtr hwnd, uint min, uint max, uint remove);
    [DllImport("user32.dll")] public static extern IntPtr DispatchMessageW(IntPtr msg);
    [DllImport("gdi32.dll")] public static extern int ChoosePixelFormat(IntPtr hdc, IntPtr pfd);
    [DllImport("gdi32.dll")] public static extern int SetPixelFormat(IntPtr hdc, int format, IntPtr pfd);
    [DllImport("gdi32.dll")] public static extern int SwapBuffers(IntPtr hdc);
    [DllImport("opengl32.dll")] public static extern IntPtr wglCreateContext(IntPtr hdc);
    [DllImport("opengl32.dll")] public static extern int wglMakeCurrent(IntPtr hdc, IntPtr rc);
    [DllImport("opengl32.dll")] public static extern int wglDeleteContext(IntPtr rc);
}
