// Rosetta Code: Web scraping - https://rosettacode.org/wiki/Web_scraping
// Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The WSL micromamba Vala environment has no libsoup, so there is no HTTP client here: this program reads only the
// saved page rsc/utc_page.html (the same page the other languages fall back to) and extracts the time with GLib.Regex.
string? first_group (string page, string pattern) {
    try {
        var re = new Regex (pattern);
        MatchInfo mi;
        if (re.match (page, 0, out mi)) {
            return mi.fetch (1);
        }
    } catch (RegexError e) {
        stderr.printf ("regex error: %s\n", e.message);
    }
    return null;
}

int main (string[] args) {
    string page;
    try {
        FileUtils.get_contents ("rsc/utc_page.html", out page);
    } catch (FileError e) {
        stderr.printf ("cannot read rsc/utc_page.html: %s\n", e.message);
        return 1;
    }
    var t = first_group (page, "id=ct\\s[^>]*>([^<]*)<");
    var d = first_group (page, "id=ctdat>([^<]*)<");
    if (t == null || d == null) {
        stderr.printf ("time not found in page\n");
        return 1;
    }
    print ("%s %s UTC\n", d, t);
    return 0;
}
