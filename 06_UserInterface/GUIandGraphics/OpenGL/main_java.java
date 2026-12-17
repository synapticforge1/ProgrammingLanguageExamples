// Rosetta Code: OpenGL - https://rosettacode.org/wiki/OpenGL
// Adapted from the Rosetta Code Java solution (GFDL 1.3), with LWJGL's Display and GL11 replaced by a Win32 window and WGL through java.lang.foreign, closing itself after about a second (D67). See ATTRIBUTION.md.
import java.lang.foreign.*;
import java.lang.invoke.MethodHandle;
import java.nio.charset.StandardCharsets;

import static java.lang.foreign.ValueLayout.*;

public class Main {
	static final int GL_COLOR_BUFFER_BIT = 0x4000, GL_DEPTH_BUFFER_BIT = 0x100, GL_SMOOTH = 0x1D01, GL_TRIANGLES = 4;
	static final int GL_PROJECTION = 0x1701, GL_MODELVIEW = 0x1700, GL_RGB = 0x1907, GL_UNSIGNED_BYTE = 0x1401, GL_VIEWPORT = 0x0BA2;
	static final int WS_OVERLAPPEDWINDOW = 0xCF0000, WS_VISIBLE = 0x10000000;

	static final Arena arena = Arena.ofAuto();
	static final Linker linker = Linker.nativeLinker();
	static final SymbolLookup user32 = SymbolLookup.libraryLookup("user32", arena);
	static final SymbolLookup gdi32 = SymbolLookup.libraryLookup("gdi32", arena);
	static final SymbolLookup kernel32 = SymbolLookup.libraryLookup("kernel32", arena);
	static final SymbolLookup opengl32 = SymbolLookup.libraryLookup("opengl32", arena);

	static MethodHandle fn(SymbolLookup lib, String name, MemoryLayout ret, MemoryLayout... args) {
		FunctionDescriptor d = ret == null ? FunctionDescriptor.ofVoid(args) : FunctionDescriptor.of(ret, args);
		return linker.downcallHandle(lib.find(name).orElseThrow(), d);
	}

	static final MethodHandle GetModuleHandleW = fn(kernel32, "GetModuleHandleW", ADDRESS, ADDRESS);
	static final MethodHandle RegisterClassW = fn(user32, "RegisterClassW", JAVA_SHORT, ADDRESS);
	static final MethodHandle AdjustWindowRect = fn(user32, "AdjustWindowRect", JAVA_INT, ADDRESS, JAVA_INT, JAVA_INT);
	static final MethodHandle CreateWindowExW = fn(user32, "CreateWindowExW", ADDRESS, JAVA_INT, ADDRESS, ADDRESS, JAVA_INT,
		JAVA_INT, JAVA_INT, JAVA_INT, JAVA_INT, ADDRESS, ADDRESS, ADDRESS, ADDRESS);
	static final MethodHandle GetDC = fn(user32, "GetDC", ADDRESS, ADDRESS);
	static final MethodHandle ReleaseDC = fn(user32, "ReleaseDC", JAVA_INT, ADDRESS, ADDRESS);
	static final MethodHandle DestroyWindow = fn(user32, "DestroyWindow", JAVA_INT, ADDRESS);
	static final MethodHandle PeekMessageW = fn(user32, "PeekMessageW", JAVA_INT, ADDRESS, ADDRESS, JAVA_INT, JAVA_INT, JAVA_INT);
	static final MethodHandle DispatchMessageW = fn(user32, "DispatchMessageW", JAVA_LONG, ADDRESS);
	static final MethodHandle ChoosePixelFormat = fn(gdi32, "ChoosePixelFormat", JAVA_INT, ADDRESS, ADDRESS);
	static final MethodHandle SetPixelFormat = fn(gdi32, "SetPixelFormat", JAVA_INT, ADDRESS, JAVA_INT, ADDRESS);
	static final MethodHandle SwapBuffers = fn(gdi32, "SwapBuffers", JAVA_INT, ADDRESS);
	static final MethodHandle wglCreateContext = fn(opengl32, "wglCreateContext", ADDRESS, ADDRESS);
	static final MethodHandle wglMakeCurrent = fn(opengl32, "wglMakeCurrent", JAVA_INT, ADDRESS, ADDRESS);
	static final MethodHandle wglDeleteContext = fn(opengl32, "wglDeleteContext", JAVA_INT, ADDRESS);
	static final MethodHandle glClearColor = fn(opengl32, "glClearColor", null, JAVA_FLOAT, JAVA_FLOAT, JAVA_FLOAT, JAVA_FLOAT);
	static final MethodHandle glClear = fn(opengl32, "glClear", null, JAVA_INT);
	static final MethodHandle glShadeModel = fn(opengl32, "glShadeModel", null, JAVA_INT);
	static final MethodHandle glLoadIdentity = fn(opengl32, "glLoadIdentity", null);
	static final MethodHandle glTranslatef = fn(opengl32, "glTranslatef", null, JAVA_FLOAT, JAVA_FLOAT, JAVA_FLOAT);
	static final MethodHandle glBegin = fn(opengl32, "glBegin", null, JAVA_INT);
	static final MethodHandle glEnd = fn(opengl32, "glEnd", null);
	static final MethodHandle glColor3f = fn(opengl32, "glColor3f", null, JAVA_FLOAT, JAVA_FLOAT, JAVA_FLOAT);
	static final MethodHandle glVertex2f = fn(opengl32, "glVertex2f", null, JAVA_FLOAT, JAVA_FLOAT);
	static final MethodHandle glFlush = fn(opengl32, "glFlush", null);
	static final MethodHandle glViewport = fn(opengl32, "glViewport", null, JAVA_INT, JAVA_INT, JAVA_INT, JAVA_INT);
	static final MethodHandle glMatrixMode = fn(opengl32, "glMatrixMode", null, JAVA_INT);
	static final MethodHandle glOrtho = fn(opengl32, "glOrtho", null, JAVA_DOUBLE, JAVA_DOUBLE, JAVA_DOUBLE, JAVA_DOUBLE, JAVA_DOUBLE, JAVA_DOUBLE);
	static final MethodHandle glReadPixels = fn(opengl32, "glReadPixels", null, JAVA_INT, JAVA_INT, JAVA_INT, JAVA_INT, JAVA_INT, JAVA_INT, ADDRESS);
	static final MethodHandle glGetIntegerv = fn(opengl32, "glGetIntegerv", null, JAVA_INT, ADDRESS);

	// The static methods below stand for the GL11 functions of the same name; they call the handles above.
	static void gl(MethodHandle h, Object... args) {
		try {
			h.invokeWithArguments(args);
		} catch (Throwable t) {
			throw new RuntimeException(t);
		}
	}

	static Object call(MethodHandle h, Object... args) {
		try {
			return h.invokeWithArguments(args);
		} catch (Throwable t) {
			throw new RuntimeException(t);
		}
	}

	static void glClearColor(float r, float g, float b, float a) { gl(glClearColor, r, g, b, a); }
	static void glClear(int mask) { gl(glClear, mask); }
	static void glShadeModel(int mode) { gl(glShadeModel, mode); }
	static void glLoadIdentity() { gl(glLoadIdentity); }
	static void glTranslatef(float x, float y, float z) { gl(glTranslatef, x, y, z); }
	static void glBegin(int mode) { gl(glBegin, mode); }
	static void glEnd() { gl(glEnd); }
	static void glColor3f(float r, float g, float b) { gl(glColor3f, r, g, b); }
	static void glVertex2f(float x, float y) { gl(glVertex2f, x, y); }
	static void glFlush() { gl(glFlush); }
	static void glMatrixMode(int mode) { gl(glMatrixMode, mode); }
	static void glOrtho(double l, double r, double b, double t, double n, double f) { gl(glOrtho, l, r, b, t, n, f); }
	static void glViewport(int x, int y, int w, int h) { gl(glViewport, x, y, w, h); }

	public void run() {
		MemorySegment inst = (MemorySegment) call(GetModuleHandleW, MemorySegment.NULL);
		// A window class whose window procedure is the system's default one, so no callback is needed.
		MemorySegment cls = arena.allocateFrom("GLTriangle", StandardCharsets.UTF_16LE);
		MemorySegment wc = arena.allocate(72);
		wc.set(JAVA_LONG, 8, user32.find("DefWindowProcW").orElseThrow().address());
		wc.set(JAVA_LONG, 24, inst.address());
		wc.set(JAVA_LONG, 64, cls.address());
		call(RegisterClassW, wc);
		MemorySegment rect = arena.allocate(16);
		rect.set(JAVA_INT, 8, 640);
		rect.set(JAVA_INT, 12, 480);
		call(AdjustWindowRect, rect, WS_OVERLAPPEDWINDOW, 0);
		MemorySegment hwnd = (MemorySegment) call(CreateWindowExW, 0, cls, arena.allocateFrom("Triangle", StandardCharsets.UTF_16LE),
			WS_OVERLAPPEDWINDOW | WS_VISIBLE, 100, 100, rect.get(JAVA_INT, 8) - rect.get(JAVA_INT, 0),
			rect.get(JAVA_INT, 12) - rect.get(JAVA_INT, 4), MemorySegment.NULL, MemorySegment.NULL, inst, MemorySegment.NULL);
		System.out.println("Window created: Triangle");

		MemorySegment hdc = (MemorySegment) call(GetDC, hwnd);
		MemorySegment pfd = arena.allocate(40);
		pfd.set(JAVA_SHORT, 0, (short) 40);
		pfd.set(JAVA_SHORT, 2, (short) 1);
		pfd.set(JAVA_INT, 4, 0x4 | 0x20 | 0x1); // draw to window, support OpenGL, double buffer
		pfd.set(JAVA_BYTE, 9, (byte) 32); // cColorBits
		pfd.set(JAVA_BYTE, 23, (byte) 24); // cDepthBits
		call(SetPixelFormat, hdc, call(ChoosePixelFormat, hdc, pfd), pfd);
		MemorySegment rc = (MemorySegment) call(wglCreateContext, hdc);
		call(wglMakeCurrent, hdc, rc);
		System.out.println(rc.address() != 0 ? "OpenGL context created" : "OpenGL context failed");

		glViewport(0, 0, 640, 480);
		glMatrixMode(GL_PROJECTION);
		glLoadIdentity();
		glOrtho(-30, 30, -30, 30, -30, 30);
		glMatrixMode(GL_MODELVIEW);

		MemorySegment viewport = arena.allocate(16);
		MemorySegment msg = arena.allocate(48);
		int[][] colours = new int[5][];
		int[][] points = {{170, 130}, {460, 125}, {165, 340}, {267, 200}, {600, 400}};
		for (int frame = 0; frame < 60; frame++) {
			render();
			if (frame == 0) {
				gl(glGetIntegerv, GL_VIEWPORT, viewport);
				for (int i = 0; i < points.length; i++) {
					colours[i] = pixel(points[i][0], points[i][1]);
				}
			}
			call(SwapBuffers, hdc);
			while ((int) call(PeekMessageW, msg, MemorySegment.NULL, 0, 0, 1) != 0) {
				call(DispatchMessageW, msg);
			}
			try {
				Thread.sleep(16);
			} catch (InterruptedException e) {
				break;
			}
		}
		System.out.printf("Viewport: %d %d %d %d%n", viewport.get(JAVA_INT, 0), viewport.get(JAVA_INT, 4),
			viewport.get(JAVA_INT, 8), viewport.get(JAVA_INT, 12));
		System.out.println("Pixel near red vertex: " + name(colours[0]));
		System.out.println("Pixel near green vertex: " + name(colours[1]));
		System.out.println("Pixel near blue vertex: " + name(colours[2]));
		System.out.println("Pixel at centroid: " + name(colours[3]));
		System.out.printf("Pixel outside triangle: %d %d %d%n", colours[4][0], colours[4][1], colours[4][2]);

		call(wglMakeCurrent, MemorySegment.NULL, MemorySegment.NULL);
		call(wglDeleteContext, rc);
		call(ReleaseDC, hwnd, hdc);
		call(DestroyWindow, hwnd);
		System.out.println("Window closed");
	}

	// The colour of the pixel at (x, y), counted from the bottom left of the window.
	static int[] pixel(int x, int y) {
		MemorySegment p = arena.allocate(4);
		gl(glReadPixels, x, y, 1, 1, GL_RGB, GL_UNSIGNED_BYTE, p);
		return new int[] {p.get(JAVA_BYTE, 0) & 0xFF, p.get(JAVA_BYTE, 1) & 0xFF, p.get(JAVA_BYTE, 2) & 0xFF};
	}

	// The triangle's corners are at pixels (160,120) red, (480,120) green and (160,360) blue.
	static String name(int[] c) {
		int r = c[0], g = c[1], b = c[2];
		if (r > 192 && g < 64 && b < 64) return "red";
		if (g > 192 && r < 64 && b < 64) return "green";
		if (b > 192 && r < 64 && g < 64) return "blue";
		if (Math.abs(r - g) <= 4 && Math.abs(g - b) <= 4 && r > 70 && r < 100) return "grey";
		return "other";
	}

	public void render() {

		glClearColor(0.2f, 0.2f, 0.2f, 0.0f);
		glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);

		glShadeModel(GL_SMOOTH);

		glLoadIdentity();
		glTranslatef(-15.0f, -15.0f, 0.0f);

		glBegin(GL_TRIANGLES);
		glColor3f(1.0f, 0.0f, 0.0f);
		glVertex2f(0.0f, 0.0f);
		glColor3f(0.0f, 1.0f, 0.0f);
		glVertex2f(30f, 0.0f);
		glColor3f(0.0f, 0.0f, 1.0f);
		glVertex2f(0.0f, 30.0f);
		glEnd();

	}

	public static void main(String[] args) {
		Main openGlExmpl = new Main();
		openGlExmpl.run();
	}

}
