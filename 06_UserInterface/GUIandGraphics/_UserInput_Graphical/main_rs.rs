// Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The script below does what a user would: it fills the two fields and clicks Submit. The page then calls uiSubmit, which ends the program.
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

// The page's arguments arrive as a JSON list, here ["75000","Hello, World"]. Text with quotes or backslashes needs a JSON parser.
extern "C" fn submit(_id: *const c_char, arguments: *const c_char, window: Window) {
    let all = unsafe { CStr::from_ptr(arguments) }.to_string_lossy();
    if let Some((number, text)) = all.trim_start_matches("[\"").trim_end_matches("\"]").split_once("\",\"") {
        println!("String entered: {text}");
        println!("Integer entered: {}", number.parse::<i32>().unwrap_or(0));
    }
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
        webview_set_title(window, c"Input Example".as_ptr());
        webview_set_size(window, 400, 300, 0);
        webview_bind(window, c"uiSubmit".as_ptr(), submit, window);
        webview_init(window, c"window.addEventListener('DOMContentLoaded', () => { document.getElementById('strInput').value = 'Hello, World'; document.getElementById('numInput').value = '75000'; setTimeout(() => document.getElementById('submitBtn').click(), 1000); });".as_ptr());
        webview_set_html(window, html.as_ptr());
        println!("Window created");
        webview_run(window); // until submit ends it
        webview_destroy(window);
    }
    println!("Window closed");
}
