# Rosetta Code: Yahoo! search interface - https://rosettacode.org/wiki/Yahoo!_search_interface
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo's standard library has no regular expressions, so the three fields of each result are cut out with
# String.find (same markers as the Python pattern). Yahoo! now answers scripts with 403/bot checks and no longer
# uses this markup, so the live site is not used: page N of the search is read from the saved sample page
# rsc/yahoo_results_p<N>.html.


def fix(x: String) -> String:
    # remove <...> tags, then turn &amp; into &
    var out = String()
    var in_tag = False
    for ch in x.codepoint_slices():
        if ch == "<":
            in_tag = True
        elif ch == ">" and in_tag:
            in_tag = False
        elif not in_tag:
            out += ch
    return out.replace("&amp;", "&")


struct YahooResult(Copyable):
    var title: String
    var content: String
    var url: String

    def __init__(out self, title: String, content: String, url: String):
        self.title = title
        self.content = content
        self.url = url


struct YahooSearch(Copyable):
    var query: String
    var page: Int
    var content: String

    def __init__(out self, query: String, page: Int = 1) raises:
        self.query = query
        self.page = page
        # the live URL would be http://search.yahoo.com/search?p=<query>&b=<(page-1)*10+1> (not used, see above)
        with open("rsc/yahoo_results_p" + String(page) + ".html", "r") as f:
            self.content = f.read()

    def getresults(self) -> List[YahooResult]:
        var results = List[YahooResult]()
        var open_tag = '<a class="yschttl spt" href="'
        var pos = 0
        while True:
            var a = self.content.find(open_tag, pos)
            if a < 0:
                break
            var href_end = self.content.find('">', a + open_tag.byte_length())
            if href_end < 0:
                break
            var t0 = href_end + 2
            var t1 = self.content.find("</a></h3></div>", t0)
            if t1 < 0:
                break
            var c0 = t1 + "</a></h3></div>".byte_length()
            var c1 = self.content.find("</div>", c0)
            if c1 < 0:
                break
            var u_open = self.content.find("<span class=url>", c1)
            if u_open < 0:
                break
            var u0 = u_open + "<span class=url>".byte_length()
            var u1 = self.content.find("</span>", u0)
            if u1 < 0:
                break
            results.append(
                YahooResult(
                    fix(String(self.content[byte=t0:t1])),
                    fix(String(self.content[byte=c0:c1])),
                    fix(String(self.content[byte=u0:u1])),
                )
            )
            pos = u1
        return results^

    def getnextpage(self) raises -> YahooSearch:
        return YahooSearch(self.query, self.page + 1)


def show(x: YahooSearch):
    print("Page " + String(x.page))
    for result in x.getresults():
        print("Title: " + result.title)
        print("Summary: " + result.content)
        print("URL: " + result.url)
        print()


def main() raises:
    var x = YahooSearch("rosetta code")
    show(x)
    show(x.getnextpage())
