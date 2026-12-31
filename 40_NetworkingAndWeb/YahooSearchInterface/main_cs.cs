// Rosetta Code: Yahoo! search interface - https://rosettacode.org/wiki/Yahoo!_search_interface
// Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Yahoo! now answers scripts with 403/bot checks and no longer uses this markup, so the live site is not used:
// page N of the search is read from the saved sample page rsc/yahoo_results_p<N>.html.
using System.Text.RegularExpressions;

var s = new YahooSearch("rosetta code");
Show(s);
Show(s.NextPage);

static void Show(YahooSearch x)
{
    Console.WriteLine($"Page {x.Page}");
    foreach (var r in x.SearchResults)
    {
        Console.WriteLine($"Title: {r.Title}");
        Console.WriteLine($"Summary: {r.Content}");
        Console.WriteLine($"URL: {r.Url}");
        Console.WriteLine();
    }
}

record YahooResult(string Title, string Content, string Url);

class YahooSearch
{
    public string Query { get; }
    public int Page { get; }
    // the live URL this page would have been fetched from (not used, see above)
    public string Url { get; }
    string content;

    public YahooSearch(string query, int page = 1)
    {
        Query = query;
        Page = page;
        Url = $"http://search.yahoo.com/search?p={query}&b={(page - 1) * 10 + 1}";
        content = File.ReadAllText($"rsc/yahoo_results_p{page}.html");
    }

    public List<YahooResult> SearchResults
    {
        get
        {
            var results = new List<YahooResult>();
            var re = new Regex("<a class=\"yschttl spt\" href=\".+?\">(.+?)</a></h3></div>(.+?)</div>.*?<span class=url>(.+?)</span>");
            foreach (Match m in re.Matches(content))
                results.Add(new YahooResult(Fix(m.Groups[1].Value), Fix(m.Groups[2].Value), Fix(m.Groups[3].Value)));
            return results;
        }
    }

    public YahooSearch NextPage => new YahooSearch(Query, Page + 1);

    static string Fix(string x) => Regex.Replace(x, "<[^<]*?>", "").Replace("&amp;", "&");
}
