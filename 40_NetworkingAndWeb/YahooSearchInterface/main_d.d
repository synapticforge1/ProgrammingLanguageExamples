// Rosetta Code: Yahoo! search interface - https://rosettacode.org/wiki/Yahoo!_search_interface
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for the saved sample page and the folder's output. See ATTRIBUTION.md.
// Yahoo! now answers scripts with 403/bot checks and no longer uses this markup, so the live site (std.net.curl in the
// RC solution) is not used: page N of the search is read from the saved sample page rsc/yahoo_results_p<N>.html.
import std.stdio, std.regex, std.algorithm, std.string, std.file, std.array;

struct YahooResult {
    string url, title, content;
}

struct YahooSearch {
    private string query, content;
    private uint page;
    string url; // the live URL this page would have been fetched from (not used, see above)

    this(string query_, uint page_ = 1) {
        this.query = query_;
        this.page = page_;
        this.url = "http://search.yahoo.com/search?p=%s&b=%d".format(query, (page - 1) * 10 + 1);
        this.content = readText("rsc/yahoo_results_p%d.html".format(page));
    }

    @property results() const {
        immutable re = `<a class="yschttl spt" href="(?P<link>[^"]*)">(?P<linkText>.*?)</a></h3></div>` ~
                       `(?P<abstract>.*?)</div>.*?<span class=url>(?P<url>.*?)</span>`;

        const clean = (string s) => s.replace("<[^>]*>".regex("g"), "").replace("&amp;", "&");

        return content.matchAll(re.regex("g")).map!(m => YahooResult(
            clean(m.captures["url"]),
            clean(m.captures["linkText"]),
            clean(m.captures["abstract"])
        )).array;
    }

    YahooSearch nextPage() const {
        return YahooSearch(query, page + 1);
    }

    void show() const {
        writefln("Page %d", page);
        foreach (r; results)
            writef("Title: %s\nSummary: %s\nURL: %s\n\n", r.title, r.content, r.url);
    }
}

void main() {
    auto x = YahooSearch("rosetta code");
    x.show();
    x.nextPage().show();
}
