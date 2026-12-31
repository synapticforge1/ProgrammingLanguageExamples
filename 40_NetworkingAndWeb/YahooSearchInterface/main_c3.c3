// Rosetta Code: Yahoo! search interface - https://rosettacode.org/wiki/Yahoo!_search_interface
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Yahoo! now answers scripts with 403/bot checks and no longer uses this markup, so the live site is not used:
// page N of the search is read from the saved sample page rsc/yahoo_results_p<N>.html.
// The markup is matched with plain string searches instead of a regex library.
module yahoo;
import std::io;
import std::io::file;
import std::collections::list;

struct YahooResult
{
	String title, content, url;
}

struct YahooSearch
{
	String query;
	int page;
	String url; // the live URL this page would have been fetched from (not used, see above)
	String content;
}

// strip <...> tags and decode &amp;, like RC's fix()
fn String fix(String s)
{
	DString sb;
	sb.tinit();
	usz i = 0;
	while (i < s.len)
	{
		if (s[i] == '<')
		{
			while (i < s.len && s[i] != '>')
			{
				i++;
			}
			i++;
		}
		else if (s.len - i >= 5 && s[i:5] == "&amp;")
		{
			sb.append_char('&');
			i += 5;
		}
		else
		{
			sb.append_char(s[i]);
			i++;
		}
	}
	return sb.str_view();
}

// index of needle in s, or -1
fn int find(String s, String needle)
{
	long i = s.index_of(needle) ?? -1;
	return (int)i;
}

fn YahooSearch search_open(String query, int page)
{
	String name = string::tformat("rsc/yahoo_results_p%d.html", page);
	char[] data = file::load_temp(name)!!;
	return {
		.query = query,
		.page = page,
		.url = string::tformat("http://search.yahoo.com/search?p=%s&b=%d", query, (page - 1) * 10 + 1),
		.content = (String)data,
	};
}

// <a class="yschttl spt" href="...">TITLE</a></h3></div>SUMMARY</div> ... <span class=url>URL</span>
fn YahooResult[] search_results(YahooSearch* s)
{
	List{YahooResult} results;
	results.tinit();
	String pos = s.content;
	while (true)
	{
		int a = find(pos, "<a class=\"yschttl spt\" href=\"");
		if (a < 0) break;
		String rest = pos[a..];
		int t = find(rest, "\">");
		if (t < 0) break;
		rest = rest[t + 2..];
		int b = find(rest, "</a></h3></div>");
		if (b < 0) break;
		String title = rest[:b];
		rest = rest["</a></h3></div>".len + b..];
		int c = find(rest, "</div>");
		if (c < 0) break;
		String summary = rest[:c];
		rest = rest[c..];
		int u = find(rest, "<span class=url>");
		if (u < 0) break;
		rest = rest["<span class=url>".len + u..];
		int ue = find(rest, "</span>");
		if (ue < 0) break;
		results.push({ fix(title), fix(summary), fix(rest[:ue]) });
		pos = rest[ue..];
	}
	return results.array_view();
}

fn YahooSearch search_next(YahooSearch* s)
{
	return search_open(s.query, s.page + 1);
}

fn void show(YahooSearch* x)
{
	io::printfn("Page %d", x.page);
	foreach (r : search_results(x))
	{
		io::printf("Title: %s\nSummary: %s\nURL: %s\n\n", r.title, r.content, r.url);
	}
}

fn void main()
{
	YahooSearch x = search_open("rosetta code", 1);
	show(&x);
	YahooSearch y = search_next(&x);
	show(&y);
}
