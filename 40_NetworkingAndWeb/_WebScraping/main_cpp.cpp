// Rosetta Code: Web scraping - https://rosettacode.org/wiki/Web_scraping
// Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The C++ standard library has no HTTP client, so the live fetch shells out to `curl` via popen.
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <iostream>
#include <regex>
#include <sstream>
#include <string>

static const char *URL = "https://www.timeanddate.com/worldclock/timezone/utc";
static const char *SAVED = "rsc/utc_page.html";

static bool fetch_live(std::string &out) {
    FILE *p = popen("curl -sfL -m 15 -A \"Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120 Safari/537.36\" \"https://www.timeanddate.com/worldclock/timezone/utc\"", "r");
    if (!p) return false;
    char buf[8192];
    size_t n;
    while ((n = fread(buf, 1, sizeof buf, p)) > 0) out.append(buf, n);
    return pclose(p) == 0 && !out.empty();
}

int main(int argc, char **argv) {
    const char *env = std::getenv("RC_OFFLINE");
    bool offline = env && std::strcmp(env, "1") == 0;
    for (int i = 1; i < argc; i++) if (std::strcmp(argv[i], "--offline") == 0) offline = true;

    std::string page;
    bool ok = false;
    if (!offline) {
        ok = fetch_live(page);
        if (!ok) { page.clear(); std::cerr << "live fetch failed, using saved page " << SAVED << "\n"; }
    }
    if (!ok) {
        std::ifstream f(SAVED, std::ios::binary);
        std::stringstream ss;
        ss << f.rdbuf();
        page = ss.str();
    }

    std::smatch t, d;
    if (!std::regex_search(page, t, std::regex(R"(id=ct\s[^>]*>([^<]*)<)")) ||
        !std::regex_search(page, d, std::regex(R"(id=ctdat>([^<]*)<)"))) {
        std::cerr << "time not found in page\n";
        return 1;
    }
    std::cout << d[1].str() << " " << t[1].str() << " UTC\n";
    (void)URL;
}
