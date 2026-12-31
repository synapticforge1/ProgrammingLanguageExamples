// Rosetta Code: Yahoo! search interface - https://rosettacode.org/wiki/Yahoo!_search_interface
// Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Yahoo! now answers scripts with 403/bot checks and no longer uses this markup, so the live site is not used:
// page N of the search is read from the saved sample page rsc/yahoo_results_p<N>.html.
import java.io.File

fun fix(x: String): String = x.replace(Regex("<[^<]*?>"), "").replace("&amp;", "&")

data class YahooResult(val title: String, val content: String, val url: String)

class YahooSearch(val query: String, val page: Int = 1) {
    // the live URL this page would have been fetched from (not used, see above)
    val url = "http://search.yahoo.com/search?p=$query&b=${(page - 1) * 10 + 1}"
    private val content = File("rsc/yahoo_results_p$page.html").readText()

    val searchResults: List<YahooResult>
        get() = Regex("<a class=\"yschttl spt\" href=\".+?\">(.+?)</a></h3></div>(.+?)</div>.*?<span class=url>(.+?)</span>")
            .findAll(content).map { YahooResult(fix(it.groupValues[1]), fix(it.groupValues[2]), fix(it.groupValues[3])) }.toList()

    val nextPage: YahooSearch
        get() = YahooSearch(query, page + 1)
}

fun show(x: YahooSearch) {
    println("Page ${x.page}")
    for (r in x.searchResults) {
        println("Title: ${r.title}")
        println("Summary: ${r.content}")
        println("URL: ${r.url}")
        println()
    }
}

fun main() {
    val x = YahooSearch("rosetta code")
    show(x)
    show(x.nextPage)
}
