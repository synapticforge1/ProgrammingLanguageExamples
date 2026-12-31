// Rosetta Code: Yahoo! search interface - https://rosettacode.org/wiki/Yahoo!_search_interface
// Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Yahoo! now answers scripts with 403/bot checks and no longer uses this markup, so the live site is not used:
// page N of the search is read from the saved sample page rsc/yahoo_results_p<N>.html.
// The markup is matched with plain string searches instead of a regex.
import os

// strip <...> tags and decode &amp;, like RC's fix()
fn fix(x string) string {
	mut out := []u8{}
	mut in_tag := false
	for c in x.bytes() {
		if c == `<` {
			in_tag = true
		} else if c == `>` && in_tag {
			in_tag = false
		} else if !in_tag {
			out << c
		}
	}
	return out.bytestr().replace('&amp;', '&')
}

struct YahooResult {
	title   string
	content string
	url     string
}

struct YahooSearch {
	query   string
	page    int
	url     string // the live URL this page would have been fetched from (not used, see above)
	content string
}

fn new_search(query string, page int) YahooSearch {
	content := os.read_file('rsc/yahoo_results_p${page}.html') or { panic(err) }
	return YahooSearch{
		query: query
		page: page
		url: 'http://search.yahoo.com/search?p=${query}&b=${(page - 1) * 10 + 1}'
		content: content
	}
}

// <a class="yschttl spt" href="...">TITLE</a></h3></div>SUMMARY</div> ... <span class=url>URL</span>
fn (s YahooSearch) search_results() []YahooResult {
	mut results := []YahooResult{}
	mut rest := s.content
	for {
		a := rest.index('<a class="yschttl spt" href="') or { break }
		mut r := rest[a..]
		t := r.index('">') or { break }
		r = r[t + 2..]
		b := r.index('</a></h3></div>') or { break }
		title := r[..b]
		r = r[b + '</a></h3></div>'.len..]
		c := r.index('</div>') or { break }
		summary := r[..c]
		r = r[c..]
		u := r.index('<span class=url>') or { break }
		r = r[u + '<span class=url>'.len..]
		e := r.index('</span>') or { break }
		results << YahooResult{fix(title), fix(summary), fix(r[..e])}
		rest = r[e..]
	}
	return results
}

fn (s YahooSearch) next_page() YahooSearch {
	return new_search(s.query, s.page + 1)
}

fn show(x YahooSearch) {
	println('Page ${x.page}')
	for r in x.search_results() {
		println('Title: ${r.title}')
		println('Summary: ${r.content}')
		println('URL: ${r.url}')
		println('')
	}
}

fn main() {
	x := new_search('rosetta code', 1)
	show(x)
	show(x.next_page())
}
