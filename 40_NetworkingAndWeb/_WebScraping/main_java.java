// Rosetta Code: Web scraping - https://rosettacode.org/wiki/Web_scraping
// Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.file.Files;
import java.nio.file.Path;
import java.time.Duration;
import java.util.Arrays;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class Main {
    static final String URL = "https://www.timeanddate.com/worldclock/timezone/utc";
    static final String SAVED = "rsc/utc_page.html";

    static String fetchLive() throws Exception {
        HttpClient client = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(15))
                .followRedirects(HttpClient.Redirect.NORMAL).build();
        HttpRequest req = HttpRequest.newBuilder(URI.create(URL)).timeout(Duration.ofSeconds(15))
                .header("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120 Safari/537.36")
                .build();
        HttpResponse<String> resp = client.send(req, HttpResponse.BodyHandlers.ofString());
        if (resp.statusCode() != 200) throw new RuntimeException("HTTP " + resp.statusCode());
        return resp.body();
    }

    public static void main(String[] args) throws Exception {
        boolean offline = "1".equals(System.getenv("RC_OFFLINE")) || Arrays.asList(args).contains("--offline");
        String page = null;
        if (!offline) {
            try {
                page = fetchLive();
            } catch (Exception e) {
                System.err.println("live fetch failed, using saved page " + SAVED + ": " + e);
            }
        }
        if (page == null) page = Files.readString(Path.of(SAVED));

        Matcher t = Pattern.compile("id=ct\\s[^>]*>([^<]*)<").matcher(page);
        Matcher d = Pattern.compile("id=ctdat>([^<]*)<").matcher(page);
        if (!t.find() || !d.find()) {
            System.err.println("time not found in page");
            System.exit(1);
        }
        System.out.println(d.group(1) + " " + t.group(1) + " UTC");
    }
}
