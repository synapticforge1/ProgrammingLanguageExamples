# Rosetta Code: Yahoo! search interface - https://rosettacode.org/wiki/Yahoo!_search_interface
# Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Yahoo! now answers scripts with 403/bot checks and no longer uses this markup, so the live site is not used:
# page N of the search is read from the saved sample page rsc/yahoo_results_p<N>.html.
def fix [x: string] {
    $x | str replace --all --regex '<[^<]*?>' '' | str replace --all '&amp;' '&'
}

# a search object: query + page, the (unused) live URL and the saved page content
def yahoo-search [query: string, page: int = 1] {
    {
        query: $query
        page: $page
        url: $"http://search.yahoo.com/search?p=($query)&b=(($page - 1) * 10 + 1)"
        content: (open --raw $"rsc/yahoo_results_p($page).html")
    }
}

def search-results [s: record] {
    $s.content
    | parse --regex '<a class="yschttl spt" href=".+?">(.+?)</a></h3></div>(.+?)</div>.*?<span class=url>(.+?)</span>'
    | each {|m| {title: (fix $m.capture0), content: (fix $m.capture1), url: (fix $m.capture2)} }
}

def next-page [s: record] {
    yahoo-search $s.query ($s.page + 1)
}

def show [x: record] {
    print $"Page ($x.page)"
    for r in (search-results $x) {
        print $"Title: ($r.title)"
        print $"Summary: ($r.content)"
        print $"URL: ($r.url)"
        print ""
    }
}

let x = yahoo-search "rosetta code"
show $x
show (next-page $x)
