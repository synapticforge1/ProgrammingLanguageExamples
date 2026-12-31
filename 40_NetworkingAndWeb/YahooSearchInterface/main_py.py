# Rosetta Code: Yahoo! search interface - https://rosettacode.org/wiki/Yahoo!_search_interface
# Adapted from the Rosetta Code Python solution (GFDL 1.3) saved earlier in this collection (YahooSearchInterface_py.py), updated for Python 3 and the saved result pages. See ATTRIBUTION.md.
# Yahoo! now answers scripts with 403/bot checks and no longer uses this markup, so the live site is
# not used: page N of the search is read from the saved sample page rsc/yahoo_results_p<N>.html.
import re


def fix(x):
    p = re.compile(r'<[^<]*?>')
    return p.sub('', x).replace('&amp;', '&')


class YahooSearch:
    def __init__(self, query, page=1):
        self.query = query
        self.page = page
        # the live URL this page would have been fetched from (not used, see above)
        self.url = "http://search.yahoo.com/search?p=%s&b=%s" % (self.query, ((self.page - 1) * 10 + 1))
        with open("rsc/yahoo_results_p%d.html" % self.page, encoding="utf-8") as f:
            self.content = f.read()

    def getresults(self):
        self.results = []

        for i in re.findall('<a class="yschttl spt" href=".+?">(.+?)</a></h3></div>(.+?)</div>.*?<span class=url>(.+?)</span>', self.content):
            title = fix(i[0])
            content = fix(i[1])
            url = fix(i[2])

            self.results.append(YahooResult(title, content, url))

        return self.results

    def getnextpage(self):
        return YahooSearch(self.query, self.page + 1)

    search_results = property(fget=getresults)
    nextpage = property(fget=getnextpage)


class YahooResult:
    def __init__(self, title, content, url):
        self.title = title
        self.content = content
        self.url = url


def show(x):
    print("Page %d" % x.page)
    for result in x.search_results:
        print("Title: " + result.title)
        print("Summary: " + result.content)
        print("URL: " + result.url)
        print()


x = YahooSearch("rosetta code")
show(x)
show(x.nextpage)
