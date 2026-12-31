// Rosetta Code: Yahoo! search interface - https://rosettacode.org/wiki/Yahoo!_search_interface
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Yahoo! now answers scripts with 403/bot checks and no longer uses this markup, so the live site is not used:
// page N of the search is read from the saved sample page rsc/yahoo_results_p<N>.html.
// The markup is matched with plain string searches instead of a regex library.
package main

import "core:fmt"
import "core:os"
import "core:strings"

YahooResult :: struct {
	title, content, url: string,
}

YahooSearch :: struct {
	query:   string,
	page:    int,
	url:     string, // the live URL this page would have been fetched from (not used, see above)
	content: string,
}

// strip <...> tags and decode &amp;, like RC's fix()
fix :: proc(s: string) -> string {
	sb: strings.Builder
	i := 0
	for i < len(s) {
		if s[i] == '<' {
			for i < len(s) && s[i] != '>' {
				i += 1
			}
			i += 1
		} else if strings.has_prefix(s[i:], "&amp;") {
			strings.write_byte(&sb, '&')
			i += 5
		} else {
			strings.write_byte(&sb, s[i])
			i += 1
		}
	}
	return strings.to_string(sb)
}

search_open :: proc(query: string, page: int) -> YahooSearch {
	name := fmt.aprintf("rsc/yahoo_results_p%d.html", page)
	data, err := os.read_entire_file_from_path(name, context.allocator)
	if err != nil {
		fmt.eprintln("cannot read", name)
		os.exit(1)
	}
	return YahooSearch{
		query = query,
		page = page,
		url = fmt.aprintf("http://search.yahoo.com/search?p=%s&b=%d", query, (page - 1) * 10 + 1),
		content = string(data),
	}
}

// <a class="yschttl spt" href="...">TITLE</a></h3></div>SUMMARY</div> ... <span class=url>URL</span>
search_results :: proc(s: ^YahooSearch) -> [dynamic]YahooResult {
	results: [dynamic]YahooResult
	pos := s.content
	for {
		a := strings.index(pos, "<a class=\"yschttl spt\" href=\"")
		if a < 0 {break}
		rest := pos[a:]
		t := strings.index(rest, "\">")
		if t < 0 {break}
		rest = rest[t + 2:]
		b := strings.index(rest, "</a></h3></div>")
		if b < 0 {break}
		title := rest[:b]
		rest = rest[b + len("</a></h3></div>"):]
		c := strings.index(rest, "</div>")
		if c < 0 {break}
		summary := rest[:c]
		rest = rest[c:]
		u := strings.index(rest, "<span class=url>")
		if u < 0 {break}
		rest = rest[u + len("<span class=url>"):]
		ue := strings.index(rest, "</span>")
		if ue < 0 {break}
		append(&results, YahooResult{fix(title), fix(summary), fix(rest[:ue])})
		pos = rest[ue:]
	}
	return results
}

search_next :: proc(s: ^YahooSearch) -> YahooSearch {
	return search_open(s.query, s.page + 1)
}

show :: proc(x: ^YahooSearch) {
	fmt.printf("Page %d\n", x.page)
	for r in search_results(x) {
		fmt.printf("Title: %s\nSummary: %s\nURL: %s\n\n", r.title, r.content, r.url)
	}
}

main :: proc() {
	x := search_open("rosetta code", 1)
	show(&x)
	y := search_next(&x)
	show(&y)
}
