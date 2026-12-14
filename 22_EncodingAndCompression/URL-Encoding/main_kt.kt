// Rosetta Code: URL encoding - https://rosettacode.org/wiki/URL_encoding
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data (a space is %20, not +; "-._*" are escaped too). See ATTRIBUTION.md.
import java.net.URLEncoder

fun main() {
    for (url in listOf("http://foo bar/", "Hello, World! ~-._*'()+ é€")) {
        // URLEncoder encodes a space to +; a literal + is already %2B, so the swap to %20 is safe
        // It keeps "-._*", so those are escaped by hand
        println(URLEncoder.encode(url, "utf-8").replace("+", "%20")
            .replace("-", "%2D").replace(".", "%2E").replace("_", "%5F").replace("*", "%2A"))
    }
}
