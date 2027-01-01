// Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The page calls runSteps, which does everything once, and then closes the window. The buttons of the page work too.
// Changed (D100): uses the webview library like the other languages (it used the crates tao and wry).
use std::ffi::{CStr, CString, c_char, c_int, c_void};
use std::ptr::null_mut;

type Window = *mut c_void;
type Callback = extern "C" fn(id: *const c_char, arguments: *const c_char, window: Window);

#[link(name = "webview")]
unsafe extern "C" {
    fn webview_create(debug: c_int, parent: *mut c_void) -> Window;
    fn webview_destroy(window: Window) -> c_int;
    fn webview_run(window: Window) -> c_int;
    fn webview_terminate(window: Window) -> c_int;
    fn webview_set_title(window: Window, title: *const c_char) -> c_int;
    fn webview_set_size(window: Window, width: c_int, height: c_int, hint: c_int) -> c_int;
    fn webview_bind(window: Window, name: *const c_char, function: Callback, argument: *mut c_void) -> c_int;
    fn webview_init(window: Window, script: *const c_char) -> c_int;
    fn webview_set_html(window: Window, html: *const c_char) -> c_int;
    fn webview_get_window(window: Window) -> *mut c_void;
    fn webview_eval(window: Window, script: *const c_char) -> c_int;
    // These functions are in window.cc, which verify.ts builds into the library.
    fn window_visible(handle: *mut c_void) -> c_int;
    fn window_minimized(handle: *mut c_void) -> c_int;
    fn window_maximized(handle: *mut c_void) -> c_int;
    fn window_x(handle: *mut c_void) -> c_int;
    fn window_y(handle: *mut c_void) -> c_int;
    fn window_width(handle: *mut c_void) -> c_int;
    fn window_height(handle: *mut c_void) -> c_int;
    fn window_exists(handle: *mut c_void) -> c_int;
    fn window_hide(handle: *mut c_void);
    fn window_show(handle: *mut c_void);
    fn window_minimize(handle: *mut c_void);
    fn window_maximize(handle: *mut c_void);
    fn window_restore(handle: *mut c_void);
    fn window_move(handle: *mut c_void, x: c_int, y: c_int);
    fn window_resize(handle: *mut c_void, width: c_int, height: c_int);
}

// Does each thing once and prints what the system then reports.
extern "C" fn run_steps(_id: *const c_char, _arguments: *const c_char, window: Window) {
    unsafe {
        let handle = webview_get_window(window);
        window_hide(handle);
        println!("Window hidden: visible={}", window_visible(handle) != 0);
        window_show(handle);
        println!("Window shown: visible={}", window_visible(handle) != 0);
        window_minimize(handle);
        println!("Window minimized: minimized={}", window_minimized(handle) != 0);
        window_restore(handle);
        println!("Window restored: minimized={} maximized={}", window_minimized(handle) != 0, window_maximized(handle) != 0);
        window_maximize(handle);
        println!("Window maximized: maximized={}", window_maximized(handle) != 0);
        window_restore(handle);
        println!("Window restored: minimized={} maximized={}", window_minimized(handle) != 0, window_maximized(handle) != 0);
        window_move(handle, 100, 80);
        println!("Window moved: x={} y={}", window_x(handle), window_y(handle));
        window_resize(handle, 640, 480);
        println!("Window resized: width={} height={}", window_width(handle), window_height(handle));
        webview_eval(window, c"setTimeout(uiTerminate, 1000)".as_ptr());
    }
}

// The three buttons of the page.
extern "C" fn maximize(_id: *const c_char, _arguments: *const c_char, window: Window) {
    unsafe {
        let handle = webview_get_window(window);
        if window_maximized(handle) != 0 { window_restore(handle) } else { window_maximize(handle) }
    }
}

extern "C" fn minimize(_id: *const c_char, _arguments: *const c_char, window: Window) {
    unsafe { window_minimize(webview_get_window(window)) };
}

extern "C" fn terminate(_id: *const c_char, _arguments: *const c_char, window: Window) {
    unsafe { webview_terminate(window) };
}

fn main() {
    let html = CString::new(std::fs::read_to_string("rsc/index.html").expect("cannot read rsc/index.html")).unwrap();
    unsafe {
        let window = webview_create(0, null_mut());
        if window.is_null() {
            println!("Window not created");
            std::process::exit(1);
        }
        webview_set_title(window, c"Universal Window Manager".as_ptr());
        webview_set_size(window, 800, 600, 0);
        webview_bind(window, c"runSteps".as_ptr(), run_steps, window);
        webview_bind(window, c"uiMaximize".as_ptr(), maximize, window);
        webview_bind(window, c"uiMinimize".as_ptr(), minimize, window);
        webview_bind(window, c"uiTerminate".as_ptr(), terminate, window);
        webview_init(window, c"window.addEventListener('DOMContentLoaded', () => setTimeout(runSteps, 500));".as_ptr());
        webview_set_html(window, html.as_ptr());
        println!("Window created: Universal Window Manager");
        let handle = webview_get_window(window);
        webview_run(window); // until terminate ends it
        webview_destroy(window);
        println!("Window closed: exists={}", window_exists(handle) != 0);
    }
}
