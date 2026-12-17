// Rosetta Code: OpenGL - https://rosettacode.org/wiki/OpenGL
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Runtime.InteropServices
open System.Threading

module Win32 =
    [<DllImport("kernel32.dll", CharSet = CharSet.Unicode)>]
    extern IntPtr GetModuleHandleW(string name)
    [<DllImport("kernel32.dll", CharSet = CharSet.Ansi)>]
    extern IntPtr GetProcAddress(IntPtr m, string name)
    [<DllImport("user32.dll")>]
    extern uint16 RegisterClassW(IntPtr wc)
    [<DllImport("user32.dll")>]
    extern int AdjustWindowRect(int[] rect, uint32 style, int menu)
    [<DllImport("user32.dll", CharSet = CharSet.Unicode)>]
    extern IntPtr CreateWindowExW(uint32 ex, string cls, string title, uint32 style, int x, int y, int w, int h, IntPtr parent, IntPtr menu, IntPtr inst, IntPtr param)
    [<DllImport("user32.dll")>]
    extern IntPtr GetDC(IntPtr hwnd)
    [<DllImport("user32.dll")>]
    extern int ReleaseDC(IntPtr hwnd, IntPtr hdc)
    [<DllImport("user32.dll")>]
    extern int DestroyWindow(IntPtr hwnd)
    [<DllImport("user32.dll")>]
    extern int PeekMessageW(IntPtr msg, IntPtr hwnd, uint32 min, uint32 max, uint32 remove)
    [<DllImport("user32.dll")>]
    extern IntPtr DispatchMessageW(IntPtr msg)
    [<DllImport("gdi32.dll")>]
    extern int ChoosePixelFormat(IntPtr hdc, IntPtr pfd)
    [<DllImport("gdi32.dll")>]
    extern int SetPixelFormat(IntPtr hdc, int format, IntPtr pfd)
    [<DllImport("gdi32.dll")>]
    extern int SwapBuffers(IntPtr hdc)
    [<DllImport("opengl32.dll")>]
    extern IntPtr wglCreateContext(IntPtr hdc)
    [<DllImport("opengl32.dll")>]
    extern int wglMakeCurrent(IntPtr hdc, IntPtr rc)
    [<DllImport("opengl32.dll")>]
    extern int wglDeleteContext(IntPtr rc)

module GL =
    [<DllImport("opengl32.dll")>]
    extern void glClearColor(float32 r, float32 g, float32 b, float32 a)
    [<DllImport("opengl32.dll")>]
    extern void glClear(uint32 mask)
    [<DllImport("opengl32.dll")>]
    extern void glShadeModel(uint32 mode)
    [<DllImport("opengl32.dll")>]
    extern void glLoadIdentity()
    [<DllImport("opengl32.dll")>]
    extern void glTranslatef(float32 x, float32 y, float32 z)
    [<DllImport("opengl32.dll")>]
    extern void glBegin(uint32 mode)
    [<DllImport("opengl32.dll")>]
    extern void glEnd()
    [<DllImport("opengl32.dll")>]
    extern void glColor3f(float32 r, float32 g, float32 b)
    [<DllImport("opengl32.dll")>]
    extern void glVertex2f(float32 x, float32 y)
    [<DllImport("opengl32.dll")>]
    extern void glFlush()
    [<DllImport("opengl32.dll")>]
    extern void glViewport(int x, int y, int w, int h)
    [<DllImport("opengl32.dll")>]
    extern void glMatrixMode(uint32 mode)
    [<DllImport("opengl32.dll")>]
    extern void glOrtho(double l, double r, double b, double t, double n, double f)
    [<DllImport("opengl32.dll")>]
    extern void glReadPixels(int x, int y, int w, int h, uint32 format, uint32 kind, byte[] data)
    [<DllImport("opengl32.dll")>]
    extern void glGetIntegerv(uint32 name, int[] data)

let renderFrame () =
    GL.glClearColor(0.2f, 0.2f, 0.2f, 0f)
    GL.glClear(0x4000u ||| 0x100u)

    GL.glShadeModel(0x1D01u)

    GL.glLoadIdentity()
    GL.glTranslatef(-15.0f, -15.0f, 0.0f)

    GL.glBegin(4u)
    GL.glColor3f(1.0f, 0.0f, 0.0f)
    GL.glVertex2f(0.0f, 0.0f)
    GL.glColor3f(0.0f, 1.0f, 0.0f)
    GL.glVertex2f(30f, 0.0f)
    GL.glColor3f(0.0f, 0.0f, 1.0f)
    GL.glVertex2f(0.0f, 30.0f)
    GL.glEnd()
    GL.glFlush()

// The colour of the pixel at (x, y), counted from the bottom left of the window.
let pixel x y =
    let p = Array.zeroCreate<byte> 4
    GL.glReadPixels(x, y, 1, 1, 0x1907u, 0x1401u, p)
    [| int p.[0]; int p.[1]; int p.[2] |]

// The triangle's corners are at pixels (160,120) red, (480,120) green and (160,360) blue.
let name (c: int[]) =
    let r, g, b = c.[0], c.[1], c.[2]
    if r > 192 && g < 64 && b < 64 then "red"
    elif g > 192 && r < 64 && b < 64 then "green"
    elif b > 192 && r < 64 && g < 64 then "blue"
    elif abs (r - g) <= 4 && abs (g - b) <= 4 && r > 70 && r < 100 then "grey"
    else "other"

let inst = Win32.GetModuleHandleW(null)
// A window class whose window procedure is the system's default one, so no callback is needed.
let wc = Marshal.AllocHGlobal(72)
for i in 0 .. 8 .. 64 do Marshal.WriteInt64(wc, i, 0L)
Marshal.WriteIntPtr(wc, 8, Win32.GetProcAddress(Win32.GetModuleHandleW("user32.dll"), "DefWindowProcW"))
Marshal.WriteIntPtr(wc, 24, inst)
Marshal.WriteIntPtr(wc, 64, Marshal.StringToHGlobalUni("GLTriangle"))
Win32.RegisterClassW(wc) |> ignore
let rect = [| 0; 0; 640; 480 |]
Win32.AdjustWindowRect(rect, 0xCF0000u, 0) |> ignore
let hwnd =
    Win32.CreateWindowExW(0u, "GLTriangle", "Triangle", 0xCF0000u ||| 0x10000000u, 100, 100,
                          rect.[2] - rect.[0], rect.[3] - rect.[1], IntPtr.Zero, IntPtr.Zero, inst, IntPtr.Zero)
printfn "Window created: Triangle"

let hdc = Win32.GetDC(hwnd)
let pfd = Marshal.AllocHGlobal(40)
for i in 0 .. 4 .. 36 do Marshal.WriteInt32(pfd, i, 0)
Marshal.WriteInt16(pfd, 0, 40s)
Marshal.WriteInt16(pfd, 2, 1s)
Marshal.WriteInt32(pfd, 4, 0x4 ||| 0x20 ||| 0x1) // draw to window, support OpenGL, double buffer
Marshal.WriteByte(pfd, 9, 32uy) // cColorBits
Marshal.WriteByte(pfd, 23, 24uy) // cDepthBits
Win32.SetPixelFormat(hdc, Win32.ChoosePixelFormat(hdc, pfd), pfd) |> ignore
let rc = Win32.wglCreateContext(hdc)
Win32.wglMakeCurrent(hdc, rc) |> ignore
printfn "%s" (if rc <> IntPtr.Zero then "OpenGL context created" else "OpenGL context failed")

GL.glMatrixMode(0x1701u)
GL.glViewport(0, 0, 640, 480)
GL.glLoadIdentity()
GL.glOrtho(-30.0, 30.0, -30.0, 30.0, -30.0, 30.0)
GL.glMatrixMode(0x1700u)

let viewport = Array.zeroCreate<int> 4
let points = [| (170, 130); (460, 125); (165, 340); (267, 200); (600, 400) |]
let mutable colours : int[][] = Array.empty
let msg = Marshal.AllocHGlobal(48)
for frame in 0 .. 59 do
    renderFrame ()
    if frame = 0 then
        GL.glGetIntegerv(0x0BA2u, viewport)
        colours <- points |> Array.map (fun (x, y) -> pixel x y)
    Win32.SwapBuffers(hdc) |> ignore
    while Win32.PeekMessageW(msg, IntPtr.Zero, 0u, 0u, 1u) <> 0 do
        Win32.DispatchMessageW(msg) |> ignore
    Thread.Sleep(16)
printfn "Viewport: %d %d %d %d" viewport.[0] viewport.[1] viewport.[2] viewport.[3]
printfn "Pixel near red vertex: %s" (name colours.[0])
printfn "Pixel near green vertex: %s" (name colours.[1])
printfn "Pixel near blue vertex: %s" (name colours.[2])
printfn "Pixel at centroid: %s" (name colours.[3])
printfn "Pixel outside triangle: %d %d %d" colours.[4].[0] colours.[4].[1] colours.[4].[2]

Win32.wglMakeCurrent(IntPtr.Zero, IntPtr.Zero) |> ignore
Win32.wglDeleteContext(rc) |> ignore
Win32.ReleaseDC(hwnd, hdc) |> ignore
Win32.DestroyWindow(hwnd) |> ignore
printfn "Window closed"
