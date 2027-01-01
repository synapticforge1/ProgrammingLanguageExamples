// Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The script below does what a user would: it fills the two fields and clicks Submit. The page then calls uiSubmit, which ends the program.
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

// The page's arguments arrive as a JSON list, here ["75000","Hello, World"]. Text with quotes or backslashes needs a JSON parser.
fn void submit(ZString id, ZString arguments, void* window)
{
	String all = arguments.str_view();
	if (try middle = all.index_of("\",\""))
	{
		io::printfn("String entered: %s", all[middle + 3 : all.len - middle - 5]);
		io::printfn("Integer entered: %d", all[2 : middle - 2].to_int() ?? 0);
	}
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
	webview_set_title(window, "Input Example");
	webview_set_size(window, 400, 300, 0);
	webview_bind(window, "uiSubmit", &submit, window);
	webview_init(window, "window.addEventListener('DOMContentLoaded', () => { document.getElementById('strInput').value = 'Hello, World'; document.getElementById('numInput').value = '75000'; setTimeout(() => document.getElementById('submitBtn').click(), 1000); });");
	webview_set_html(window, html.zstr_tcopy());
	io::printn("Window created");
	webview_run(window); // until submit ends it
	webview_destroy(window);
	io::printn("Window closed");
	return 0;
}
