// Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The page calls runSteps, which does everything once, and then closes the window. The buttons of the page work too.
import std::io;

alias Callback = fn void(ZString id, ZString arguments, void* window);
extern fn void* webview_create(CInt debug, void* parent);
extern fn CInt webview_destroy(void* window);
extern fn CInt webview_run(void* window);
extern fn CInt webview_terminate(void* window);
extern fn CInt webview_set_title(void* window, ZString title);
extern fn CInt webview_set_size(void* window, CInt width, CInt height, CInt hint);
extern fn CInt webview_bind(void* window, ZString name, Callback function, void* argument);
extern fn CInt webview_init(void* window, ZString script);
extern fn CInt webview_set_html(void* window, ZString html);
extern fn void* webview_get_window(void* window);
extern fn CInt webview_eval(void* window, ZString script);
// These functions are in window.cc, which verify.ts builds into the library.
extern fn CInt window_visible(void* handle);
extern fn CInt window_minimized(void* handle);
extern fn CInt window_maximized(void* handle);
extern fn CInt window_x(void* handle);
extern fn CInt window_y(void* handle);
extern fn CInt window_width(void* handle);
extern fn CInt window_height(void* handle);
extern fn CInt window_exists(void* handle);
extern fn void window_hide(void* handle);
extern fn void window_show(void* handle);
extern fn void window_minimize(void* handle);
extern fn void window_maximize(void* handle);
extern fn void window_restore(void* handle);
extern fn void window_move(void* handle, CInt x, CInt y);
extern fn void window_resize(void* handle, CInt width, CInt height);

const char[*] HTML = $embed("rsc/index.html");

// Does each thing once and prints what the system then reports.
fn void run_steps(ZString id, ZString arguments, void* window)
{
	void* handle = webview_get_window(window);
	window_hide(handle);
	io::printfn("Window hidden: visible=%s", window_visible(handle) != 0);
	window_show(handle);
	io::printfn("Window shown: visible=%s", window_visible(handle) != 0);
	window_minimize(handle);
	io::printfn("Window minimized: minimized=%s", window_minimized(handle) != 0);
	window_restore(handle);
	io::printfn("Window restored: minimized=%s maximized=%s", window_minimized(handle) != 0, window_maximized(handle) != 0);
	window_maximize(handle);
	io::printfn("Window maximized: maximized=%s", window_maximized(handle) != 0);
	window_restore(handle);
	io::printfn("Window restored: minimized=%s maximized=%s", window_minimized(handle) != 0, window_maximized(handle) != 0);
	window_move(handle, 100, 80);
	io::printfn("Window moved: x=%s y=%s", window_x(handle), window_y(handle));
	window_resize(handle, 640, 480);
	io::printfn("Window resized: width=%s height=%s", window_width(handle), window_height(handle));
	webview_eval(window, "setTimeout(uiTerminate, 1000)");
}

// The three buttons of the page.
fn void maximize(ZString id, ZString arguments, void* window)
{
	void* handle = webview_get_window(window);
	if (window_maximized(handle) != 0)
	{
		window_restore(handle);
	}
	else
	{
		window_maximize(handle);
	}
}

fn void minimize(ZString id, ZString arguments, void* window)
{
	window_minimize(webview_get_window(window));
}

fn void terminate(ZString id, ZString arguments, void* window)
{
	webview_terminate(window);
}

fn int main()
{
	void* window = webview_create(0, null);
	if (!window)
	{
		io::printn("Window not created");
		return 1;
	}
	String html = (String)HTML[..];
	webview_set_title(window, "Universal Window Manager");
	webview_set_size(window, 800, 600, 0);
	webview_bind(window, "runSteps", &run_steps, window);
	webview_bind(window, "uiMaximize", &maximize, window);
	webview_bind(window, "uiMinimize", &minimize, window);
	webview_bind(window, "uiTerminate", &terminate, window);
	webview_init(window, "window.addEventListener('DOMContentLoaded', () => setTimeout(runSteps, 500));");
	webview_set_html(window, html.zstr_tcopy());
	io::printn("Window created: Universal Window Manager");
	void* handle = webview_get_window(window);
	webview_run(window); // until terminate ends it
	webview_destroy(window);
	io::printfn("Window closed: exists=%s", window_exists(handle) != 0);
	return 0;
}
