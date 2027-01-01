// Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// After a second the page calls closeWindow with its heading: the program prints it and closes the window.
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
}

// The page's arguments arrive as a JSON list, here ["..."].
extern "C" fn close_window(_id: *const c_char, arguments: *const c_char, window: Window) {
    let text = unsafe { CStr::from_ptr(arguments) }.to_string_lossy();
    println!("The page shows: {}", text.trim_start_matches("[\"").trim_end_matches("\"]"));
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
        webview_set_title(window, c"Hello".as_ptr());
        webview_set_size(window, 800, 600, 0);
        webview_bind(window, c"closeWindow".as_ptr(), close_window, window);
        webview_init(window, c"window.addEventListener('DOMContentLoaded', () => setTimeout(() => closeWindow(document.querySelector('h1').textContent), 1000));".as_ptr());
        webview_set_html(window, html.as_ptr());
        println!("Window created: Hello");
        webview_run(window); // until close_window ends it
        webview_destroy(window);
    }
    println!("Window closed");
}
