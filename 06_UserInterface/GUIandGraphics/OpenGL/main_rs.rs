// Rosetta Code: OpenGL - https://rosettacode.org/wiki/OpenGL
// Transliterated from main_c.c (Rosetta Code's Rust solution uses the glutin and glow crates and a GL 4.1 context, which a one-file build does not use here; D67: Win32 window and WGL through extern "system"). Task text: GFDL 1.3. See ATTRIBUTION.md.
use std::ffi::c_void;
use std::ptr::{null, null_mut};
use std::thread::sleep;
use std::time::Duration;

const GL_COLOR_BUFFER_BIT: u32 = 0x4000;
const GL_DEPTH_BUFFER_BIT: u32 = 0x100;
const GL_SMOOTH: u32 = 0x1D01;
const GL_TRIANGLES: u32 = 4;
const GL_PROJECTION: u32 = 0x1701;
const GL_MODELVIEW: u32 = 0x1700;
const GL_RGB: u32 = 0x1907;
const GL_UNSIGNED_BYTE: u32 = 0x1401;
const GL_VIEWPORT: u32 = 0x0BA2;
const WS_OVERLAPPEDWINDOW: u32 = 0xCF0000;
const WS_VISIBLE: u32 = 0x10000000;

#[repr(C)]
struct WndClass {
    style: u32,
    wnd_proc: *const c_void,
    cls_extra: i32,
    wnd_extra: i32,
    inst: *mut c_void,
    icon: *mut c_void,
    cursor: *mut c_void,
    background: *mut c_void,
    menu_name: *const u16,
    class_name: *const u16,
}

#[repr(C)]
struct Rect {
    left: i32,
    top: i32,
    right: i32,
    bottom: i32,
}

#[repr(C)]
struct PixelFormatDescriptor {
    size: u16,
    version: u16,
    flags: u32,
    pixel_type: u8,
    color_bits: u8,
    rest: [u8; 30],
}

#[link(name = "user32")]
unsafe extern "system" {
    fn DefWindowProcW(hwnd: *mut c_void, msg: u32, wparam: usize, lparam: isize) -> isize;
    fn RegisterClassW(wc: *const WndClass) -> u16;
    fn AdjustWindowRect(rect: *mut Rect, style: u32, menu: i32) -> i32;
    fn CreateWindowExW(ex: u32, class: *const u16, title: *const u16, style: u32, x: i32, y: i32, w: i32, h: i32,
        parent: *mut c_void, menu: *mut c_void, inst: *mut c_void, param: *mut c_void) -> *mut c_void;
    fn GetDC(hwnd: *mut c_void) -> *mut c_void;
    fn ReleaseDC(hwnd: *mut c_void, hdc: *mut c_void) -> i32;
    fn DestroyWindow(hwnd: *mut c_void) -> i32;
    fn PeekMessageW(msg: *mut u8, hwnd: *mut c_void, min: u32, max: u32, remove: u32) -> i32;
    fn DispatchMessageW(msg: *const u8) -> isize;
}
#[link(name = "gdi32")]
unsafe extern "system" {
    fn ChoosePixelFormat(hdc: *mut c_void, pfd: *const PixelFormatDescriptor) -> i32;
    fn SetPixelFormat(hdc: *mut c_void, format: i32, pfd: *const PixelFormatDescriptor) -> i32;
    fn SwapBuffers(hdc: *mut c_void) -> i32;
}
#[link(name = "kernel32")]
unsafe extern "system" {
    fn GetModuleHandleW(name: *const u16) -> *mut c_void;
}
#[link(name = "opengl32")]
unsafe extern "system" {
    fn wglCreateContext(hdc: *mut c_void) -> *mut c_void;
    fn wglMakeCurrent(hdc: *mut c_void, rc: *mut c_void) -> i32;
    fn wglDeleteContext(rc: *mut c_void) -> i32;
    fn glClearColor(r: f32, g: f32, b: f32, a: f32);
    fn glClear(mask: u32);
    fn glShadeModel(mode: u32);
    fn glLoadIdentity();
    fn glTranslatef(x: f32, y: f32, z: f32);
    fn glBegin(mode: u32);
    fn glEnd();
    fn glColor3f(r: f32, g: f32, b: f32);
    fn glVertex2f(x: f32, y: f32);
    fn glFlush();
    fn glViewport(x: i32, y: i32, w: i32, h: i32);
    fn glMatrixMode(mode: u32);
    fn glOrtho(l: f64, r: f64, b: f64, t: f64, n: f64, f: f64);
    fn glReadPixels(x: i32, y: i32, w: i32, h: i32, format: u32, kind: u32, data: *mut u8);
    fn glGetIntegerv(name: u32, data: *mut i32);
}

fn paint() {
    unsafe {
        glClearColor(0.2, 0.2, 0.2, 0.0);
        glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);

        glShadeModel(GL_SMOOTH);

        glLoadIdentity();
        glTranslatef(-15.0, -15.0, 0.0);

        glBegin(GL_TRIANGLES);
        glColor3f(1.0, 0.0, 0.0);
        glVertex2f(0.0, 0.0);
        glColor3f(0.0, 1.0, 0.0);
        glVertex2f(30.0, 0.0);
        glColor3f(0.0, 0.0, 1.0);
        glVertex2f(0.0, 30.0);
        glEnd();

        glFlush();
    }
}

fn reshape(width: i32, height: i32) {
    unsafe {
        glViewport(0, 0, width, height);
        glMatrixMode(GL_PROJECTION);
        glLoadIdentity();
        glOrtho(-30.0, 30.0, -30.0, 30.0, -30.0, 30.0);
        glMatrixMode(GL_MODELVIEW);
    }
}

// The colour of the pixel at (x, y), counted from the bottom left of the window.
fn pixel(x: i32, y: i32) -> [i32; 3] {
    let mut p = [0u8; 4];
    unsafe { glReadPixels(x, y, 1, 1, GL_RGB, GL_UNSIGNED_BYTE, p.as_mut_ptr()) };
    [p[0] as i32, p[1] as i32, p[2] as i32]
}

// The triangle's corners are at pixels (160,120) red, (480,120) green and (160,360) blue.
fn name(c: [i32; 3]) -> &'static str {
    let [r, g, b] = c;
    if r > 192 && g < 64 && b < 64 {
        "red"
    } else if g > 192 && r < 64 && b < 64 {
        "green"
    } else if b > 192 && r < 64 && g < 64 {
        "blue"
    } else if (r - g).abs() <= 4 && (g - b).abs() <= 4 && r > 70 && r < 100 {
        "grey"
    } else {
        "other"
    }
}

fn wide(s: &str) -> Vec<u16> {
    s.encode_utf16().chain(Some(0)).collect()
}

fn main() {
    unsafe {
        // A window class whose window procedure is the system's default one, so no callback is needed.
        let inst = GetModuleHandleW(null());
        let class = wide("GLTriangle");
        let wc = WndClass {
            style: 0,
            wnd_proc: DefWindowProcW as *const c_void,
            cls_extra: 0,
            wnd_extra: 0,
            inst,
            icon: null_mut(),
            cursor: null_mut(),
            background: null_mut(),
            menu_name: null(),
            class_name: class.as_ptr(),
        };
        RegisterClassW(&wc);
        let mut r = Rect { left: 0, top: 0, right: 640, bottom: 480 };
        AdjustWindowRect(&mut r, WS_OVERLAPPEDWINDOW, 0);
        let hwnd = CreateWindowExW(0, class.as_ptr(), wide("Triangle").as_ptr(), WS_OVERLAPPEDWINDOW | WS_VISIBLE,
            100, 100, r.right - r.left, r.bottom - r.top, null_mut(), null_mut(), inst, null_mut());
        println!("Window created: Triangle");

        let hdc = GetDC(hwnd);
        let pfd = PixelFormatDescriptor {
            size: std::mem::size_of::<PixelFormatDescriptor>() as u16,
            version: 1,
            flags: 0x4 | 0x20 | 0x1, // draw to window, support OpenGL, double buffer
            pixel_type: 0,
            color_bits: 32,
            rest: { let mut a = [0u8; 30]; a[23 - 10] = 24; a }, // cDepthBits
        };
        SetPixelFormat(hdc, ChoosePixelFormat(hdc, &pfd), &pfd);
        let rc = wglCreateContext(hdc);
        wglMakeCurrent(hdc, rc);
        println!("{}", if rc.is_null() { "OpenGL context failed" } else { "OpenGL context created" });

        reshape(640, 480);
        let mut viewport = [0i32; 4];
        let (mut red, mut green, mut blue, mut centre, mut outside) = ([0; 3], [0; 3], [0; 3], [0; 3], [0; 3]);
        for frame in 0..60 {
            paint();
            if frame == 0 {
                glGetIntegerv(GL_VIEWPORT, viewport.as_mut_ptr());
                red = pixel(170, 130);
                green = pixel(460, 125);
                blue = pixel(165, 340);
                centre = pixel(267, 200);
                outside = pixel(600, 400);
            }
            SwapBuffers(hdc);
            let mut msg = [0u8; 48];
            while PeekMessageW(msg.as_mut_ptr(), null_mut(), 0, 0, 1) != 0 {
                DispatchMessageW(msg.as_ptr());
            }
            sleep(Duration::from_millis(16));
        }
        println!("Viewport: {} {} {} {}", viewport[0], viewport[1], viewport[2], viewport[3]);
        println!("Pixel near red vertex: {}", name(red));
        println!("Pixel near green vertex: {}", name(green));
        println!("Pixel near blue vertex: {}", name(blue));
        println!("Pixel at centroid: {}", name(centre));
        println!("Pixel outside triangle: {} {} {}", outside[0], outside[1], outside[2]);

        wglMakeCurrent(null_mut(), null_mut());
        wglDeleteContext(rc);
        ReleaseDC(hwnd, hdc);
        DestroyWindow(hwnd);
        println!("Window closed");
    }
}
