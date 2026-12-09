import java.util.Base64

fun main() {
    val data = "VG8gZXJyIGlzIGh1bWFuLCBidXQgdG8gcmVhbGx5IGZvdWwgdGhpbmdzIHVwIHlvdSBuZWVkIGEgY29tcHV0ZXIuCiAgICAtLSBQYXVsIFIuIEVocmxpY2g="
    val decodedBytes = Base64.getDecoder().decode(data)
    val decodedString = String(decodedBytes, Charsets.UTF_8)
    println(decodedString)
}