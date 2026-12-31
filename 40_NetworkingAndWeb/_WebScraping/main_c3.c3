// Rosetta Code: Web scraping - https://rosettacode.org/wiki/Web_scraping
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The live fetch runs `curl` through std::os::process (C3 has no HTTP client); the regex of main_go is replaced by string searches.
import std::io;
import std::io::file;
import std::os::process;
import std::os::env;

faultdef NOT_FOUND;

const String URL = "https://www.timeanddate.com/worldclock/timezone/utc";
const String SAVED = "rsc/utc_page.html";

// Text between the '>' that ends the tag starting at `tag` and the next '<'.
fn String? element_text(String page, String tag)
{
	sz? start = page.index_of(tag);
	if (catch start) return NOT_FOUND~;
	String rest = page[start..];
	sz? gt = rest.index_of(">");
	if (catch gt) return NOT_FOUND~;
	rest = rest[gt + 1..];
	sz? lt = rest.index_of("<");
	if (catch lt) return NOT_FOUND~;
	return rest[:lt];
}

// Run curl and read its stdout to the end (reading before the exit avoids a full pipe).
fn String? fetch_live()
{
	Process p = process::spawn({
		"curl", "-sfL", "-m", "15", "-A",
		"Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120 Safari/537.36", URL }, SpawnOptions.INHERIT_ENV)!;
	defer (void)p.destroy();
	DString out = dstring::temp();
	char[] chunk = mem::talloc_array(char, 65536);
	while (true)
	{
		sz? n = p.read_stdout(chunk.ptr, chunk.len);
		if (catch n) break;
		if (n <= 0) break;
		out.append_bytes(chunk[:n]);
	}
	int code = p.join()!;
	if (code != 0) return NOT_FOUND~;
	return out.str_view();
}

fn void main(String[] args)
{
	bool offline = false;
	String? rc = env::tget_var("RC_OFFLINE");
	if (try rc) offline = rc == "1";
	foreach (a : args[1..]) if (a == "--offline") offline = true;

	String page;
	bool ok = false;
	if (!offline)
	{
		String? got = fetch_live();
		if (try got)
		{
			if (got.len > 0)
			{
				page = got;
				ok = true;
			}
		}
		if (!ok) io::eprintfn("live fetch failed, using saved page %s", SAVED);
	}
	if (!ok)
	{
		char[]? data = file::load_temp(SAVED);
		if (catch data)
		{
			io::eprintfn("cannot open %s", SAVED);
			return;
		}
		page = (String)data;
	}

	String? t = element_text(page, "id=ct ");
	String? d = element_text(page, "id=ctdat");
	if (catch t)
	{
		io::eprintn("time not found in page");
		return;
	}
	if (catch d)
	{
		io::eprintn("time not found in page");
		return;
	}
	io::printfn("%s %s UTC", d, t);
}
