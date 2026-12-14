// Rosetta Code: UTF-8 encode and decode - https://rosettacode.org/wiki/UTF-8_encode_and_decode
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.io.FileDescriptor
import java.io.FileOutputStream
import java.io.PrintStream

fun utf8Encode(codePoint: Int) = String(intArrayOf(codePoint), 0, 1).toByteArray(Charsets.UTF_8)

fun utf8Decode(bytes: ByteArray) = String(bytes, Charsets.UTF_8).codePointAt(0)

fun main(args: Array<String>) {
    // write the UTF-8 bytes whatever the console code page is
    val out = PrintStream(FileOutputStream(FileDescriptor.out), true, "UTF-8")
    val codePoints = intArrayOf(0x0041, 0x00F6, 0x0416, 0x20AC, 0x1D11E)
    out.println("Char  Name                                 Unicode  UTF-8         Decoded")
    for (codePoint in codePoints) {
        var n = if(codePoint <= 0xFFFF) 4 else 5
        // pad by code points (Formatter's %-5c would count UTF-16 units)
        out.printf("%s%s  %-35s  U+%05X  ", String(Character.toChars(codePoint)), " ".repeat(n - 1), Character.getName(codePoint), codePoint)
        val bytes = utf8Encode(codePoint)
        var s = ""
        for (byte in bytes) s += "%02X ".format(byte)
        s = s.trim()
        val decoded = utf8Decode(bytes)
        n = if(decoded <= 0xFFFF) 12 else 11
        out.printf("%-${n}s  %s\n", s, String(Character.toChars(decoded)))
    }
}
