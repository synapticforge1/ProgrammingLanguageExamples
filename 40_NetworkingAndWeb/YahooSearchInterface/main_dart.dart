// Rosetta Code: Yahoo! search interface - https://rosettacode.org/wiki/Yahoo!_search_interface
// Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Yahoo! now answers scripts with 403/bot checks and no longer uses this markup, so the live site is not used:
// page N of the search is read from the saved sample page rsc/yahoo_results_p<N>.html.
import 'dart:io';

String fix(String x) => x.replaceAll(RegExp(r'<[^<]*?>'), '').replaceAll('&amp;', '&');

class YahooResult {
  final String title, content, url;
  YahooResult(this.title, this.content, this.url);
}

class YahooSearch {
  final String query;
  final int page;
  // the live URL this page would have been fetched from (not used, see above)
  final String url;
  final String content;

  YahooSearch(this.query, [this.page = 1])
      : url = 'http://search.yahoo.com/search?p=$query&b=${(page - 1) * 10 + 1}',
        content = File('rsc/yahoo_results_p$page.html').readAsStringSync();

  List<YahooResult> get searchResults {
    final re = RegExp(r'<a class="yschttl spt" href=".+?">(.+?)</a></h3></div>(.+?)</div>.*?<span class=url>(.+?)</span>');
    return [
      for (final m in re.allMatches(content)) YahooResult(fix(m[1]!), fix(m[2]!), fix(m[3]!))
    ];
  }

  YahooSearch get nextPage => YahooSearch(query, page + 1);
}

void show(YahooSearch x) {
  print('Page ${x.page}');
  for (final r in x.searchResults) {
    print('Title: ${r.title}');
    print('Summary: ${r.content}');
    print('URL: ${r.url}');
    print('');
  }
}

void main() {
  final x = YahooSearch('rosetta code');
  show(x);
  show(x.nextPage);
}
