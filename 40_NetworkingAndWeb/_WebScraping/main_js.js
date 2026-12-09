// Rosetta Code: Web scraping - https://rosettacode.org/wiki/Web_scraping
// Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
const fs = require("fs");

const url = "https://www.timeanddate.com/worldclock/timezone/utc";
const saved = "utc_page.html";

async function main() {
  const offline = process.env.RC_OFFLINE === "1" || process.argv.includes("--offline");
  let page = null;
  if (!offline) {
    try {
      const res = await fetch(url, {
        headers: { "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120 Safari/537.36" },
        signal: AbortSignal.timeout(15000),
      });
      if (!res.ok) throw new Error("HTTP " + res.status);
      page = await res.text();
    } catch (e) {
      console.error(`live fetch failed, using saved page ${saved}: ${e.message}`);
    }
  }
  if (page === null) page = fs.readFileSync(saved, "utf8");

  const t = /id=ct\s[^>]*>([^<]*)</.exec(page);
  const d = /id=ctdat>([^<]*)</.exec(page);
  if (!t || !d) {
    console.error("time not found in page");
    process.exit(1);
  }
  console.log(`${d[1]} ${t[1]} UTC`);
}

main();
