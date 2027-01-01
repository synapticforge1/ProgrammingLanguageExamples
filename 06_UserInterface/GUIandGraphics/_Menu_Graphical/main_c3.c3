// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The script below does what a user would: it opens the menu and clicks item 3. The page then calls uiSubmit, which ends the program.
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
fn String first(ZString arguments)
{
	String text = arguments.str_view();
	return text[2:text.len - 4];
}

fn void print_line(ZString id, ZString arguments, void* unused)
{
	io::printn(first(arguments));
}

fn void submit(ZString id, ZString arguments, void* window)
{
	io::printfn("You chose : %s", first(arguments));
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
	webview_set_title(window, "M E N U");
	webview_set_size(window, 500, 450, 0);
	webview_bind(window, "printLine", &print_line, window);
	webview_bind(window, "uiSubmit", &submit, window);
	webview_init(window, "window.addEventListener('DOMContentLoaded', () => { const items = [...document.querySelectorAll('.dropdown-item')]; printLine('Menu items: ' + items.length); items.forEach(item => printLine(item.textContent)); document.getElementById('main-menu-btn').click(); setTimeout(() => { printLine('Menu item invoked: 3'); items[2].click(); }, 1000); });");
	webview_set_html(window, html.zstr_tcopy());
	io::printn("Window created: M E N U");
	webview_run(window); // until submit ends it
	webview_destroy(window);
	io::printn("Window closed");
	return 0;
}
