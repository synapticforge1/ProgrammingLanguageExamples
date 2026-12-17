# Rosetta Code: OpenGL - https://rosettacode.org/wiki/OpenGL
# Transliterated from main_c.c (Rosetta Code's Julia solution uses Makie, which is not part of Julia); ccall calls the Win32 and OpenGL functions, and the window closes itself after about a second (D67). Task text: GFDL 1.3. See ATTRIBUTION.md.
const GL_COLOR_BUFFER_BIT, GL_DEPTH_BUFFER_BIT, GL_SMOOTH, GL_TRIANGLES = 0x4000, 0x100, 0x1D01, 4
const GL_PROJECTION, GL_MODELVIEW, GL_RGB, GL_UNSIGNED_BYTE, GL_VIEWPORT = 0x1701, 0x1700, 0x1907, 0x1401, 0x0BA2
const WS_OVERLAPPEDWINDOW, WS_VISIBLE = 0x00CF0000, 0x10000000

glClearColor(r, g, b, a) = ccall((:glClearColor, "opengl32"), Cvoid, (Cfloat, Cfloat, Cfloat, Cfloat), r, g, b, a)
glClear(mask) = ccall((:glClear, "opengl32"), Cvoid, (Cuint,), mask)
glShadeModel(mode) = ccall((:glShadeModel, "opengl32"), Cvoid, (Cuint,), mode)
glLoadIdentity() = ccall((:glLoadIdentity, "opengl32"), Cvoid, ())
glTranslatef(x, y, z) = ccall((:glTranslatef, "opengl32"), Cvoid, (Cfloat, Cfloat, Cfloat), x, y, z)
glBegin(mode) = ccall((:glBegin, "opengl32"), Cvoid, (Cuint,), mode)
glEnd() = ccall((:glEnd, "opengl32"), Cvoid, ())
glColor3f(r, g, b) = ccall((:glColor3f, "opengl32"), Cvoid, (Cfloat, Cfloat, Cfloat), r, g, b)
glVertex2f(x, y) = ccall((:glVertex2f, "opengl32"), Cvoid, (Cfloat, Cfloat), x, y)
glFlush() = ccall((:glFlush, "opengl32"), Cvoid, ())
glViewport(x, y, w, h) = ccall((:glViewport, "opengl32"), Cvoid, (Cint, Cint, Cint, Cint), x, y, w, h)
glMatrixMode(mode) = ccall((:glMatrixMode, "opengl32"), Cvoid, (Cuint,), mode)
glOrtho(l, r, b, t, n, f) = ccall((:glOrtho, "opengl32"), Cvoid, (Cdouble, Cdouble, Cdouble, Cdouble, Cdouble, Cdouble), l, r, b, t, n, f)

function paint()
    glClearColor(0.2, 0.2, 0.2, 0.0)
    glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT)

    glShadeModel(GL_SMOOTH)

    glLoadIdentity()
    glTranslatef(-15.0, -15.0, 0.0)

    glBegin(GL_TRIANGLES)
    glColor3f(1.0, 0.0, 0.0)
    glVertex2f(0.0, 0.0)
    glColor3f(0.0, 1.0, 0.0)
    glVertex2f(30.0, 0.0)
    glColor3f(0.0, 0.0, 1.0)
    glVertex2f(0.0, 30.0)
    glEnd()

    glFlush()
end

function reshape(width, height)
    glViewport(0, 0, width, height)
    glMatrixMode(GL_PROJECTION)
    glLoadIdentity()
    glOrtho(-30.0, 30.0, -30.0, 30.0, -30.0, 30.0)
    glMatrixMode(GL_MODELVIEW)
end

# The colour of the pixel at (x, y), counted from the bottom left of the window.
function pixel(x, y)
    p = zeros(UInt8, 4)
    ccall((:glReadPixels, "opengl32"), Cvoid, (Cint, Cint, Cint, Cint, Cuint, Cuint, Ptr{UInt8}),
          x, y, 1, 1, GL_RGB, GL_UNSIGNED_BYTE, p)
    return Int.(p[1:3])
end

# The triangle's corners are at pixels (160,120) red, (480,120) green and (160,360) blue.
function name(c)
    r, g, b = c
    r > 192 && g < 64 && b < 64 && return "red"
    g > 192 && r < 64 && b < 64 && return "green"
    b > 192 && r < 64 && g < 64 && return "blue"
    abs(r - g) <= 4 && abs(g - b) <= 4 && 70 < r < 100 && return "grey"
    return "other"
end

# A window class whose window procedure is the system's default one, so no callback is needed.
inst = ccall((:GetModuleHandleW, "kernel32"), Ptr{Cvoid}, (Ptr{Cvoid},), C_NULL)
cls = transcode(UInt16, "GLTriangle\0")
wc = zeros(UInt64, 9)
wc[2] = UInt64(UInt(cglobal((:DefWindowProcW, "user32"))))
wc[4] = UInt64(UInt(inst))
rect = Int32[0, 0, 640, 480]
hdc = C_NULL
rc = C_NULL
hwnd = C_NULL
GC.@preserve cls wc rect begin
    wc[9] = UInt64(UInt(pointer(cls)))
    ccall((:RegisterClassW, "user32"), UInt16, (Ptr{UInt64},), wc)
    ccall((:AdjustWindowRect, "user32"), Cint, (Ptr{Int32}, UInt32, Cint), rect, WS_OVERLAPPEDWINDOW, 0)
    title = transcode(UInt16, "Triangle\0")
    global hwnd = GC.@preserve title ccall((:CreateWindowExW, "user32"), Ptr{Cvoid},
        (UInt32, Ptr{UInt16}, Ptr{UInt16}, UInt32, Cint, Cint, Cint, Cint, Ptr{Cvoid}, Ptr{Cvoid}, Ptr{Cvoid}, Ptr{Cvoid}),
        0, cls, title, WS_OVERLAPPEDWINDOW | WS_VISIBLE, 100, 100, rect[3] - rect[1], rect[4] - rect[2],
        C_NULL, C_NULL, inst, C_NULL)
end
println("Window created: Triangle")

hdc = ccall((:GetDC, "user32"), Ptr{Cvoid}, (Ptr{Cvoid},), hwnd)
pfd = zeros(UInt8, 40)
pfd[1] = 40   # nSize
pfd[3] = 1    # nVersion
pfd[5] = 0x4 | 0x20 | 0x1   # draw to window, support OpenGL, double buffer
pfd[10] = 32  # cColorBits
pfd[24] = 24  # cDepthBits
format = ccall((:ChoosePixelFormat, "gdi32"), Cint, (Ptr{Cvoid}, Ptr{UInt8}), hdc, pfd)
ccall((:SetPixelFormat, "gdi32"), Cint, (Ptr{Cvoid}, Cint, Ptr{UInt8}), hdc, format, pfd)
rc = ccall((:wglCreateContext, "opengl32"), Ptr{Cvoid}, (Ptr{Cvoid},), hdc)
ccall((:wglMakeCurrent, "opengl32"), Cint, (Ptr{Cvoid}, Ptr{Cvoid}), hdc, rc)
println(rc != C_NULL ? "OpenGL context created" : "OpenGL context failed")

reshape(640, 480)
viewport = zeros(Int32, 4)
points = [(170, 130), (460, 125), (165, 340), (267, 200), (600, 400)]
colours = Vector{Vector{Int}}()
msg = zeros(UInt8, 48)
for frame in 0:59
    paint()
    if frame == 0
        ccall((:glGetIntegerv, "opengl32"), Cvoid, (Cuint, Ptr{Int32}), GL_VIEWPORT, viewport)
        global colours = [pixel(x, y) for (x, y) in points]
    end
    ccall((:SwapBuffers, "gdi32"), Cint, (Ptr{Cvoid},), hdc)
    while ccall((:PeekMessageW, "user32"), Cint, (Ptr{UInt8}, Ptr{Cvoid}, UInt32, UInt32, UInt32), msg, C_NULL, 0, 0, 1) != 0
        ccall((:DispatchMessageW, "user32"), Int, (Ptr{UInt8},), msg)
    end
    sleep(0.016)
end
println("Viewport: ", join(viewport, " "))
println("Pixel near red vertex: ", name(colours[1]))
println("Pixel near green vertex: ", name(colours[2]))
println("Pixel near blue vertex: ", name(colours[3]))
println("Pixel at centroid: ", name(colours[4]))
println("Pixel outside triangle: ", join(colours[5], " "))

ccall((:wglMakeCurrent, "opengl32"), Cint, (Ptr{Cvoid}, Ptr{Cvoid}), C_NULL, C_NULL)
ccall((:wglDeleteContext, "opengl32"), Cint, (Ptr{Cvoid},), rc)
ccall((:ReleaseDC, "user32"), Cint, (Ptr{Cvoid}, Ptr{Cvoid}), hwnd, hdc)
ccall((:DestroyWindow, "user32"), Cint, (Ptr{Cvoid},), hwnd)
println("Window closed")
