# Rosetta Code: Yahoo! search interface - https://rosettacode.org/wiki/Yahoo!_search_interface
# Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Yahoo! now answers scripts with 403/bot checks and no longer uses this markup, so the live site is not used:
# page N of the search is read from the saved sample page rsc/yahoo_results_p<N>.html.
struct YahooResult
    title::String
    content::String
    url::String
end

fix(x) = replace(replace(x, r"<[^<]*?>" => ""), "&amp;" => "&")

struct YahooSearch
    query::String
    page::Int
    url::String      # the live URL this page would have been fetched from (not used, see above)
    content::String
end

function YahooSearch(query, page = 1)
    url = "http://search.yahoo.com/search?p=$query&b=$((page - 1) * 10 + 1)"
    YahooSearch(query, page, url, read("rsc/yahoo_results_p$page.html", String))
end

function search_results(s::YahooSearch)
    re = r"<a class=\"yschttl spt\" href=\".+?\">(.+?)</a></h3></div>(.+?)</div>.*?<span class=url>(.+?)</span>"
    [YahooResult(fix(m[1]), fix(m[2]), fix(m[3])) for m in eachmatch(re, s.content)]
end

next_page(s::YahooSearch) = YahooSearch(s.query, s.page + 1)

function show_page(x)
    println("Page ", x.page)
    for r in search_results(x)
        println("Title: ", r.title)
        println("Summary: ", r.content)
        println("URL: ", r.url)
        println()
    end
end

x = YahooSearch("rosetta code")
show_page(x)
show_page(next_page(x))
