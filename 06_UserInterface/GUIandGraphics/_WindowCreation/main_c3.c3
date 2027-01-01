// Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// After a second the page calls closeWindow with its heading: the program prints it and closes the window.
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

const char[*] HTML = $embed("rsc/index.html");

// The page's arguments arrive as a JSON list, here ["..."].
fn void close_window(ZString id, ZString arguments, void* window)
{
	String text = arguments.str_view();
	io::printfn("The page shows: %s", text[2:text.len - 4]);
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
	webview_set_title(window, "Hello");
	webview_set_size(window, 800, 600, 0);
	webview_bind(window, "closeWindow", &close_window, window);
	webview_init(window, "window.addEventListener('DOMContentLoaded', () => setTimeout(() => closeWindow(document.querySelector('h1').textContent), 1000));");
	webview_set_html(window, html.zstr_tcopy());
	io::printn("Window created: Hello");
	webview_run(window); // until close_window ends it
	webview_destroy(window);
	io::printn("Window closed");
	return 0;
}
