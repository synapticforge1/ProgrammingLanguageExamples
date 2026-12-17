// Rosetta Code: OpenGL - https://rosettacode.org/wiki/OpenGL
// Adapted from the Rosetta Code Kotlin solution (GFDL 1.3), updated for the JVM: the Kotlin Native GLUT window is replaced by a Win32 window and WGL through java.lang.foreign, closing itself after about a second (D67). See ATTRIBUTION.md.
import java.lang.foreign.*
import java.lang.foreign.ValueLayout.*
import java.lang.invoke.MethodHandle
import java.nio.charset.StandardCharsets
import kotlin.math.abs

const val GL_COLOR_BUFFER_BIT = 0x4000
const val GL_DEPTH_BUFFER_BIT = 0x100
const val GL_SMOOTH = 0x1D01
const val GL_TRIANGLES = 4
const val GL_PROJECTION = 0x1701
const val GL_MODELVIEW = 0x1700
const val GL_RGB = 0x1907
const val GL_UNSIGNED_BYTE = 0x1401
const val GL_VIEWPORT = 0x0BA2
const val WS_OVERLAPPEDWINDOW = 0xCF0000
const val WS_VISIBLE = 0x10000000

val arena: Arena = Arena.ofAuto()
val linker: Linker = Linker.nativeLinker()
val user32: SymbolLookup = SymbolLookup.libraryLookup("user32", arena)
val gdi32: SymbolLookup = SymbolLookup.libraryLookup("gdi32", arena)
val kernel32: SymbolLookup = SymbolLookup.libraryLookup("kernel32", arena)
val opengl32: SymbolLookup = SymbolLookup.libraryLookup("opengl32", arena)

fun fn(lib: SymbolLookup, name: String, ret: MemoryLayout?, vararg args: MemoryLayout): MethodHandle {
    val d = if (ret == null) FunctionDescriptor.ofVoid(*args) else FunctionDescriptor.of(ret, *args)
    return linker.downcallHandle(lib.find(name).orElseThrow(), d)
}

val getModuleHandleW = fn(kernel32, "GetModuleHandleW", ADDRESS, ADDRESS)
val registerClassW = fn(user32, "RegisterClassW", JAVA_SHORT, ADDRESS)
val adjustWindowRect = fn(user32, "AdjustWindowRect", JAVA_INT, ADDRESS, JAVA_INT, JAVA_INT)
val createWindowExW = fn(user32, "CreateWindowExW", ADDRESS, JAVA_INT, ADDRESS, ADDRESS, JAVA_INT,
    JAVA_INT, JAVA_INT, JAVA_INT, JAVA_INT, ADDRESS, ADDRESS, ADDRESS, ADDRESS)
val getDC = fn(user32, "GetDC", ADDRESS, ADDRESS)
val releaseDC = fn(user32, "ReleaseDC", JAVA_INT, ADDRESS, ADDRESS)
val destroyWindow = fn(user32, "DestroyWindow", JAVA_INT, ADDRESS)
val peekMessageW = fn(user32, "PeekMessageW", JAVA_INT, ADDRESS, ADDRESS, JAVA_INT, JAVA_INT, JAVA_INT)
val dispatchMessageW = fn(user32, "DispatchMessageW", JAVA_LONG, ADDRESS)
val choosePixelFormat = fn(gdi32, "ChoosePixelFormat", JAVA_INT, ADDRESS, ADDRESS)
val setPixelFormat = fn(gdi32, "SetPixelFormat", JAVA_INT, ADDRESS, JAVA_INT, ADDRESS)
val swapBuffers = fn(gdi32, "SwapBuffers", JAVA_INT, ADDRESS)
val wglCreateContext = fn(opengl32, "wglCreateContext", ADDRESS, ADDRESS)
val wglMakeCurrent = fn(opengl32, "wglMakeCurrent", JAVA_INT, ADDRESS, ADDRESS)
val wglDeleteContext = fn(opengl32, "wglDeleteContext", JAVA_INT, ADDRESS)
val hClearColor = fn(opengl32, "glClearColor", null, JAVA_FLOAT, JAVA_FLOAT, JAVA_FLOAT, JAVA_FLOAT)
val hClear = fn(opengl32, "glClear", null, JAVA_INT)
val hShadeModel = fn(opengl32, "glShadeModel", null, JAVA_INT)
val hLoadIdentity = fn(opengl32, "glLoadIdentity", null)
val hTranslatef = fn(opengl32, "glTranslatef", null, JAVA_FLOAT, JAVA_FLOAT, JAVA_FLOAT)
val hBegin = fn(opengl32, "glBegin", null, JAVA_INT)
val hEnd = fn(opengl32, "glEnd", null)
val hColor3f = fn(opengl32, "glColor3f", null, JAVA_FLOAT, JAVA_FLOAT, JAVA_FLOAT)
val hVertex2f = fn(opengl32, "glVertex2f", null, JAVA_FLOAT, JAVA_FLOAT)
val hFlush = fn(opengl32, "glFlush", null)
val hViewport = fn(opengl32, "glViewport", null, JAVA_INT, JAVA_INT, JAVA_INT, JAVA_INT)
val hMatrixMode = fn(opengl32, "glMatrixMode", null, JAVA_INT)
val hOrtho = fn(opengl32, "glOrtho", null, JAVA_DOUBLE, JAVA_DOUBLE, JAVA_DOUBLE, JAVA_DOUBLE, JAVA_DOUBLE, JAVA_DOUBLE)
val hReadPixels = fn(opengl32, "glReadPixels", null, JAVA_INT, JAVA_INT, JAVA_INT, JAVA_INT, JAVA_INT, JAVA_INT, ADDRESS)
val hGetIntegerv = fn(opengl32, "glGetIntegerv", null, JAVA_INT, ADDRESS)

fun call(h: MethodHandle, vararg args: Any?): Any? = h.invokeWithArguments(*args)

// The functions below stand for the OpenGL ones of the same name.
fun glClearColor(r: Float, g: Float, b: Float, a: Float) { call(hClearColor, r, g, b, a) }
fun glClear(mask: Int) { call(hClear, mask) }
fun glShadeModel(mode: Int) { call(hShadeModel, mode) }
fun glLoadIdentity() { call(hLoadIdentity) }
fun glTranslatef(x: Float, y: Float, z: Float) { call(hTranslatef, x, y, z) }
fun glBegin(mode: Int) { call(hBegin, mode) }
fun glEnd() { call(hEnd) }
fun glColor3f(r: Float, g: Float, b: Float) { call(hColor3f, r, g, b) }
fun glVertex2f(x: Float, y: Float) { call(hVertex2f, x, y) }
fun glFlush() { call(hFlush) }
fun glViewport(x: Int, y: Int, w: Int, h: Int) { call(hViewport, x, y, w, h) }
fun glMatrixMode(mode: Int) { call(hMatrixMode, mode) }
fun glOrtho(l: Double, r: Double, b: Double, t: Double, n: Double, f: Double) { call(hOrtho, l, r, b, t, n, f) }

fun paint() {
    glClearColor(0.2f, 0.2f, 0.2f, 0.0f)
    glClear(GL_COLOR_BUFFER_BIT or GL_DEPTH_BUFFER_BIT)

    glShadeModel(GL_SMOOTH)

    glLoadIdentity()
    glTranslatef(-15.0f, -15.0f, 0.0f)

    glBegin(GL_TRIANGLES)
    glColor3f(1.0f, 0.0f, 0.0f)
    glVertex2f(0.0f, 0.0f)
    glColor3f(0.0f, 1.0f, 0.0f)
    glVertex2f(30.0f, 0.0f)
    glColor3f(0.0f, 0.0f, 1.0f)
    glVertex2f(0.0f, 30.0f)
    glEnd()

    glFlush()
}

fun reshape(width: Int, height: Int) {
    glViewport(0, 0, width, height)
    glMatrixMode(GL_PROJECTION)
    glLoadIdentity()
    glOrtho(-30.0, 30.0, -30.0, 30.0, -30.0, 30.0)
    glMatrixMode(GL_MODELVIEW)
}

// The colour of the pixel at (x, y), counted from the bottom left of the window.
fun pixel(x: Int, y: Int): IntArray {
    val p = arena.allocate(4)
    call(hReadPixels, x, y, 1, 1, GL_RGB, GL_UNSIGNED_BYTE, p)
    return intArrayOf(p.get(JAVA_BYTE, 0).toInt() and 0xFF, p.get(JAVA_BYTE, 1).toInt() and 0xFF, p.get(JAVA_BYTE, 2).toInt() and 0xFF)
}

// The triangle's corners are at pixels (160,120) red, (480,120) green and (160,360) blue.
fun name(c: IntArray): String {
    val (r, g, b) = c.toList()
    return when {
        r > 192 && g < 64 && b < 64 -> "red"
        g > 192 && r < 64 && b < 64 -> "green"
        b > 192 && r < 64 && g < 64 -> "blue"
        abs(r - g) <= 4 && abs(g - b) <= 4 && r > 70 && r < 100 -> "grey"
        else -> "other"
    }
}

fun main(args: Array<String>) {
    System.setOut(java.io.PrintStream(System.out, true, "UTF-8"))
    val inst = call(getModuleHandleW, MemorySegment.NULL) as MemorySegment
    // A window class whose window procedure is the system's default one, so no callback is needed.
    val cls = arena.allocateFrom("GLTriangle", StandardCharsets.UTF_16LE)
    val wc = arena.allocate(72)
    wc.set(JAVA_LONG, 8, user32.find("DefWindowProcW").orElseThrow().address())
    wc.set(JAVA_LONG, 24, inst.address())
    wc.set(JAVA_LONG, 64, cls.address())
    call(registerClassW, wc)
    val rect = arena.allocate(16)
    rect.set(JAVA_INT, 8, 640)
    rect.set(JAVA_INT, 12, 480)
    call(adjustWindowRect, rect, WS_OVERLAPPEDWINDOW, 0)
    val hwnd = call(createWindowExW, 0, cls, arena.allocateFrom("Triangle", StandardCharsets.UTF_16LE),
        WS_OVERLAPPEDWINDOW or WS_VISIBLE, 100, 100, rect.get(JAVA_INT, 8) - rect.get(JAVA_INT, 0),
        rect.get(JAVA_INT, 12) - rect.get(JAVA_INT, 4), MemorySegment.NULL, MemorySegment.NULL, inst, MemorySegment.NULL) as MemorySegment
    println("Window created: Triangle")

    val hdc = call(getDC, hwnd) as MemorySegment
    val pfd = arena.allocate(40)
    pfd.set(JAVA_SHORT, 0, 40.toShort())
    pfd.set(JAVA_SHORT, 2, 1.toShort())
    pfd.set(JAVA_INT, 4, 0x4 or 0x20 or 0x1) // draw to window, support OpenGL, double buffer
    pfd.set(JAVA_BYTE, 9, 32.toByte()) // cColorBits
    pfd.set(JAVA_BYTE, 23, 24.toByte()) // cDepthBits
    call(setPixelFormat, hdc, call(choosePixelFormat, hdc, pfd), pfd)
    val rc = call(wglCreateContext, hdc) as MemorySegment
    call(wglMakeCurrent, hdc, rc)
    println(if (rc.address() != 0L) "OpenGL context created" else "OpenGL context failed")

    reshape(640, 480)
    val viewport = arena.allocate(16)
    val msg = arena.allocate(48)
    val points = arrayOf(intArrayOf(170, 130), intArrayOf(460, 125), intArrayOf(165, 340), intArrayOf(267, 200), intArrayOf(600, 400))
    var colours = Array(5) { IntArray(3) }
    for (frame in 0 until 60) {
        paint()
        if (frame == 0) {
            call(hGetIntegerv, GL_VIEWPORT, viewport)
            colours = Array(5) { pixel(points[it][0], points[it][1]) }
        }
        call(swapBuffers, hdc)
        while (call(peekMessageW, msg, MemorySegment.NULL, 0, 0, 1) as Int != 0) {
            call(dispatchMessageW, msg)
        }
        Thread.sleep(16)
    }
    println("Viewport: ${viewport.get(JAVA_INT, 0)} ${viewport.get(JAVA_INT, 4)} ${viewport.get(JAVA_INT, 8)} ${viewport.get(JAVA_INT, 12)}")
    println("Pixel near red vertex: ${name(colours[0])}")
    println("Pixel near green vertex: ${name(colours[1])}")
    println("Pixel near blue vertex: ${name(colours[2])}")
    println("Pixel at centroid: ${name(colours[3])}")
    println("Pixel outside triangle: ${colours[4][0]} ${colours[4][1]} ${colours[4][2]}")

    call(wglMakeCurrent, MemorySegment.NULL, MemorySegment.NULL)
    call(wglDeleteContext, rc)
    call(releaseDC, hwnd, hdc)
    call(destroyWindow, hwnd)
    println("Window closed")
}
