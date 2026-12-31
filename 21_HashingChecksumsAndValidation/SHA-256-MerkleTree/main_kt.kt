// Rosetta Code: SHA-256 Merkle tree - https://rosettacode.org/wiki/SHA-256_Merkle_tree
// Transliterated from main_java.java (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import java.io.File
import java.security.MessageDigest

fun sha256MerkleTree(bytes: ByteArray, blockSize: Int): ByteArray? {
    val md = MessageDigest.getInstance("SHA-256")
    val digests = ArrayList<ByteArray>()
    var pos = 0
    while (pos < bytes.size) {
        val n = minOf(blockSize, bytes.size - pos)
        md.reset()
        md.update(bytes, pos, n)
        digests.add(md.digest())
        pos += n
    }
    var length = digests.size
    if (length == 0) return null
    while (length > 1) {
        var j = 0
        var i = 0
        while (i < length) {
            val digest1 = digests[i]
            if (i + 1 < length) {
                md.reset()
                md.update(digest1)
                md.update(digests[i + 1])
                digests[j] = md.digest()
            } else {
                digests[j] = digest1
            }
            i += 2
            j++
        }
        length = j
    }
    return digests[0]
}

fun main(args: Array<String>) {
    val filename = if (args.isNotEmpty()) args[0] else "rsc/title.png"
    val digest = sha256MerkleTree(File(filename).readBytes(), 1024)
    if (digest != null) println(digest.joinToString("") { "%02x".format(it) })
}
