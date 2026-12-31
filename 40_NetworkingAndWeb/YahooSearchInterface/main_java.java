// Rosetta Code: Yahoo! search interface - https://rosettacode.org/wiki/Yahoo!_search_interface
// Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Yahoo! now answers scripts with 403/bot checks and no longer uses this markup, so the live site is not used:
// page N of the search is read from the saved sample page rsc/yahoo_results_p<N>.html.
import java.nio.file.*;
import java.util.*;
import java.util.regex.*;

public class Main {
    static String fix(String x) {
        return x.replaceAll("<[^<]*?>", "").replace("&amp;", "&");
    }

    record YahooResult(String title, String content, String url) {}

    static class YahooSearch {
        final String query;
        final int page;
        final String url;
        final String content;

        YahooSearch(String query, int page) throws Exception {
            this.query = query;
            this.page = page;
            // the live URL this page would have been fetched from (not used, see above)
            this.url = "http://search.yahoo.com/search?p=" + query + "&b=" + ((page - 1) * 10 + 1);
            this.content = Files.readString(Path.of("rsc/yahoo_results_p" + page + ".html"));
        }

        List<YahooResult> searchResults() {
            var results = new ArrayList<YahooResult>();
            Matcher m = Pattern.compile("<a class=\"yschttl spt\" href=\".+?\">(.+?)</a></h3></div>(.+?)</div>.*?<span class=url>(.+?)</span>").matcher(content);
            while (m.find()) results.add(new YahooResult(fix(m.group(1)), fix(m.group(2)), fix(m.group(3))));
            return results;
        }

        YahooSearch nextPage() throws Exception {
            return new YahooSearch(query, page + 1);
        }
    }

    static void show(YahooSearch x) {
        System.out.println("Page " + x.page);
        for (var r : x.searchResults()) {
            System.out.println("Title: " + r.title());
            System.out.println("Summary: " + r.content());
            System.out.println("URL: " + r.url());
            System.out.println();
        }
    }

    public static void main(String[] args) throws Exception {
        var x = new YahooSearch("rosetta code", 1);
        show(x);
        show(x.nextPage());
    }
}
