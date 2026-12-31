// Rosetta Code: Web scraping - https://rosettacode.org/wiki/Web_scraping
// Written for this collection from the task description (the Rosetta Code page could not be retrieved). Task text: GFDL 1.3. See ATTRIBUTION.md.
import java.io.File
import java.net.URI
import java.net.http.HttpClient
import java.net.http.HttpRequest
import java.net.http.HttpResponse
import java.time.Duration

const val URL = "https://www.timeanddate.com/worldclock/timezone/utc"
const val SAVED = "rsc/utc_page.html"

fun fetchLive(): String {
    val client = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(15))
        .followRedirects(HttpClient.Redirect.NORMAL).build()
    val req = HttpRequest.newBuilder(URI.create(URL)).timeout(Duration.ofSeconds(15))
        .header("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120 Safari/537.36")
        .build()
    val resp = client.send(req, HttpResponse.BodyHandlers.ofString())
    if (resp.statusCode() != 200) throw RuntimeException("HTTP ${resp.statusCode()}")
    return resp.body()
}

fun main(args: Array<String>) {
    val offline = System.getenv("RC_OFFLINE") == "1" || "--offline" in args
    var page: String? = null
    if (!offline) {
        try {
            page = fetchLive()
        } catch (e: Exception) {
            System.err.println("live fetch failed, using saved page $SAVED: $e")
        }
    }
    if (page == null) page = File(SAVED).readText()

    val t = Regex("""id=ct\s[^>]*>([^<]*)<""").find(page)
    val d = Regex("""id=ctdat>([^<]*)<""").find(page)
    if (t == null || d == null) {
        System.err.println("time not found in page")
        return
    }
    println("${d.groupValues[1]} ${t.groupValues[1]} UTC")
}
