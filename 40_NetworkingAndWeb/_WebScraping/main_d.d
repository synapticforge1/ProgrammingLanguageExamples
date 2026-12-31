// Rosetta Code: Web scraping - https://rosettacode.org/wiki/Web_scraping
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for the timeanddate.com page (the old USNO timer is gone), curl run through std.process (std.net.curl needs libcurl, absent here) and the saved-page fallback. See ATTRIBUTION.md.
import std.stdio, std.string, std.algorithm, std.file, std.process, std.regex, std.conv, std.array;

enum url = "https://www.timeanddate.com/worldclock/timezone/utc";
enum saved = "rsc/utc_page.html";

int main(string[] args) {
    bool offline = environment.get("RC_OFFLINE") == "1" || args[1 .. $].canFind("--offline");
    string page;
    if (!offline) {
        try {
            auto r = execute(["curl", "-sfL", "-m", "15", "-A",
                "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120 Safari/537.36", url]);
            if (r.status == 0 && r.output.length > 0) page = r.output;
        } catch (Exception e) {}
        if (page.length == 0)
            stderr.writeln("live fetch failed, using saved page ", saved);
    }
    if (page.length == 0) {
        try page = readText(saved);
        catch (Exception e) { stderr.writeln(e.msg); return 1; }
    }
    auto t = matchFirst(page, regex(`id=ct\s[^>]*>([^<]*)<`));
    auto d = matchFirst(page, regex(`id=ctdat>([^<]*)<`));
    if (t.empty || d.empty) {
        stderr.writeln("time not found in page");
        return 1;
    }
    writeln(d[1], " ", t[1], " UTC");
    return 0;
}
