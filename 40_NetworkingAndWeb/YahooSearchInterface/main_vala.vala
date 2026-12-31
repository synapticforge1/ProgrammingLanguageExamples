// Rosetta Code: Yahoo! search interface - https://rosettacode.org/wiki/Yahoo!_search_interface
// Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Yahoo! now answers scripts with 403/bot checks and no longer uses this markup, so the live site is not used:
// page N of the search is read from the saved sample page rsc/yahoo_results_p<N>.html.
string fix(string x) {
    try {
        var re = new Regex("<[^<]*?>");
        return re.replace(x, -1, 0, "").replace("&amp;", "&");
    } catch (RegexError e) {
        return x;
    }
}

class YahooResult : Object {
    public string title;
    public string content;
    public string url;
    public YahooResult(string title, string content, string url) {
        this.title = title;
        this.content = content;
        this.url = url;
    }
}

class YahooSearch : Object {
    public string query;
    public int page;
    public string url;  // the live URL this page would have been fetched from (not used, see above)
    public string content;

    public YahooSearch(string query, int page = 1) {
        this.query = query;
        this.page = page;
        this.url = "http://search.yahoo.com/search?p=%s&b=%d".printf(query, (page - 1) * 10 + 1);
        try {
            FileUtils.get_contents("rsc/yahoo_results_p%d.html".printf(page), out this.content);
        } catch (FileError e) {
            this.content = "";
        }
    }

    public List<YahooResult> search_results() {
        var results = new List<YahooResult>();
        try {
            var re = new Regex("<a class=\"yschttl spt\" href=\".+?\">(.+?)</a></h3></div>(.+?)</div>.*?<span class=url>(.+?)</span>");
            MatchInfo mi;
            re.match(content, 0, out mi);
            while (mi.matches()) {
                results.append(new YahooResult(fix(mi.fetch(1)), fix(mi.fetch(2)), fix(mi.fetch(3))));
                mi.next();
            }
        } catch (Error e) {
        }
        return results;
    }

    public YahooSearch next_page() {
        return new YahooSearch(query, page + 1);
    }
}

void show(YahooSearch x) {
    print("Page %d\n", x.page);
    foreach (var r in x.search_results()) {
        print("Title: %s\nSummary: %s\nURL: %s\n\n", r.title, r.content, r.url);
    }
}

void main() {
    var x = new YahooSearch("rosetta code");
    show(x);
    show(x.next_page());
}
