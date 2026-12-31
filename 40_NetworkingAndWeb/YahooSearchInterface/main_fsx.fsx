// Rosetta Code: Yahoo! search interface - https://rosettacode.org/wiki/Yahoo!_search_interface
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Yahoo! now answers scripts with 403/bot checks and no longer uses this markup, so the live site is not used:
// page N of the search is read from the saved sample page rsc/yahoo_results_p<N>.html.
open System.IO
open System.Text.RegularExpressions

let tagRe = Regex(@"<[^<]*?>")
let resultRe = Regex(@"<a class=""yschttl spt"" href="".+?"">(.+?)</a></h3></div>(.+?)</div>.*?<span class=url>(.+?)</span>", RegexOptions.Singleline)

let fix (x: string) = tagRe.Replace(x, "").Replace("&amp;", "&")

type YahooResult = { Title: string; Content: string; Url: string }

type YahooSearch(query: string, page: int) =
    // the live URL this page would have been fetched from (not used, see above)
    let url = sprintf "http://search.yahoo.com/search?p=%s&b=%d" query ((page - 1) * 10 + 1)
    let content = File.ReadAllText(sprintf "rsc/yahoo_results_p%d.html" page)
    member _.Query = query
    member _.Page = page
    member _.Url = url
    member _.SearchResults =
        [ for m in resultRe.Matches content ->
            { Title = fix m.Groups.[1].Value; Content = fix m.Groups.[2].Value; Url = fix m.Groups.[3].Value } ]
    member this.NextPage = YahooSearch(query, page + 1)

let show (x: YahooSearch) =
    printfn "Page %d" x.Page
    for r in x.SearchResults do
        printfn "Title: %s" r.Title
        printfn "Summary: %s" r.Content
        printfn "URL: %s" r.Url
        printfn ""

let x = YahooSearch("rosetta code", 1)
show x
show x.NextPage
