// Rosetta Code: Web scraping - https://rosettacode.org/wiki/Web_scraping
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// @ts-ignore
import axios from 'npm:axios@1.23.0';

const URL_LIVE = 'https://www.timeanddate.com/worldclock/timezone/utc';
const SAVED = 'rsc/utc_page.html';

async function fetchTimePage(): Promise<string> {
    const offline = Deno.env.get('RC_OFFLINE') === '1' || Deno.args.includes('--offline');
    if (!offline) {
        try {
            const response = await axios.get(URL_LIVE, {
                timeout: 10000,
                headers: { 'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120 Safari/537.36' }
            });
            return response.data;
        } catch (error) {
            // @ts-ignore
            console.error(`live fetch failed, using saved page ${SAVED}: ${error.message}`);
        }
    }
    return await Deno.readTextFile(SAVED);
}

async function fetchTimeGov(): Promise<void> {
    const page = await fetchTimePage();
    const t = /id=ct\s[^>]*>([^<]*)</.exec(page);
    const d = /id=ctdat>([^<]*)</.exec(page);
    if (!t || !d) {
        console.error('time not found in page');
        return;
    }
    console.log(`${d[1]} ${t[1]} UTC`);
}

(function main() {
    fetchTimeGov();
})()
