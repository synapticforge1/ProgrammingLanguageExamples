// Rosetta Code: Musical scale - https://rosettacode.org/wiki/Musical_scale
// Transliterated from main_py.py (the Rosetta Code Kotlin solution calls Beep through Kotlin Native; D66 asks for a WAV file instead). Task text: GFDL 1.3. See ATTRIBUTION.md.
import java.io.File
import java.nio.ByteBuffer
import java.nio.ByteOrder
import kotlin.math.PI
import kotlin.math.pow
import kotlin.math.sin

fun main() {
    val fs = 44100
    val noteSamples = 22050 // 500 ms
    val fadeLen = 2205 // 50 ms
    val names = listOf("C4", "D4", "E4", "F4", "G4", "A4", "B4", "C5")
    val semitones = intArrayOf(0, 2, 4, 5, 7, 9, 11, 12)

    val dataLen = names.size * noteSamples * 2
    val buf = ByteBuffer.allocate(44 + dataLen).order(ByteOrder.LITTLE_ENDIAN)
    buf.put("RIFF".toByteArray()).putInt(36 + dataLen)
    buf.put("WAVEfmt ".toByteArray()).putInt(16)
    buf.putShort(1).putShort(1) // PCM, mono
    buf.putInt(fs).putInt(fs * 2).putShort(2).putShort(16)
    buf.put("data".toByteArray()).putInt(dataLen)
    for (k in names.indices) {
        val freq = 440.0 * 2.0.pow((semitones[k] - 9) / 12.0)
        println("${names[k]} ${"%.2f".format(java.util.Locale.ROOT, freq)}")
        for (i in 0 until noteSamples) {
            var s = sin(freq * (i.toDouble() / fs) * 2 * PI)
            if (i >= noteSamples - fadeLen) s *= 1.0 - (i - (noteSamples - fadeLen)).toDouble() / (fadeLen - 1)
            buf.putShort((s * 32767).toInt().toShort())
        }
    }
    val dir = System.getenv("EXAMPLE_BUILD_DIR")
    if (!dir.isNullOrEmpty()) File("$dir/scale.wav").writeBytes(buf.array())
    println("Samples: ${names.size * noteSamples}")
    println("WAV bytes: ${buf.array().size}")
}
