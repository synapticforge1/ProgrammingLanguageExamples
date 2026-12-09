import java.util.Base64
import java.net.URL

fun main() {
    val url = URL("http://rosettacode.org/favicon.ico")
    val connection = url.openConnection()
    val data = connection.getInputStream().readBytes()
    val encoded = Base64.getEncoder().encodeToString(data)
    println(encoded)
}