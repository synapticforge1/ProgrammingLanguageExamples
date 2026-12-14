// Rosetta Code: Morse code - https://rosettacode.org/wiki/Morse_code
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data: it keeps the hashMapOf code table and the toMorseCode/playMorseCode/beep steps, but writes morse.wav (D32) instead of playing through javax.sound. See ATTRIBUTION.md.
import java.io.File
import java.nio.ByteBuffer
import java.nio.ByteOrder

val morseCode = hashMapOf(
    '!' to "---.", '"' to ".-..-.", '$' to "...-..-", '\'' to ".----.", '(' to "-.--.", ')' to "-.--.-",
    '+' to ".-.-.", ',' to "--..--", '-' to "-....-", '.' to ".-.-.-", '/' to "-..-.",
    '0' to "-----", '1' to ".----", '2' to "..---", '3' to "...--", '4' to "....-",
    '5' to ".....", '6' to "-....", '7' to "--...", '8' to "---..", '9' to "----.",
    ':' to "---...", ';' to "-.-.-.", '=' to "-...-", '?' to "..--..", '@' to ".--.-.",
    'A' to ".-", 'B' to "-...", 'C' to "-.-.", 'D' to "-..", 'E' to ".", 'F' to "..-.",
    'G' to "--.", 'H' to "....", 'I' to "..", 'J' to ".---", 'K' to "-.-", 'L' to ".-..",
    'M' to "--", 'N' to "-.", 'O' to "---", 'P' to ".--.", 'Q' to "--.-", 'R' to ".-.",
    'S' to "...", 'T' to "-", 'U' to "..-", 'V' to "...-", 'W' to ".--", 'X' to "-..-",
    'Y' to "-.--", 'Z' to "--..",
    '[' to "-.--.", ']' to "-.--.-", '_' to "..--.-"
)

const val UNIT_MS = 50      // element time in ms
const val FREQ = 1280       // tone frequency in Hz
const val RATE = 44100

val audio = ArrayList<Short>()

// Integer-only samples (a triangle wave) so every language writes the same bytes.
fun beep(frequency: Int, durationInMs: Int) {
    val count = RATE * durationInMs / 1000
    for (i in 0 until count) {
        var s = 0
        if (frequency != 0) {
            val p = i * frequency % RATE
            s = 2 * (if (p < 11025) p else if (p < 33075) 22050 - p else p - RATE)
        }
        audio.add(s.toShort())
    }
}

fun main() {
    val message = "The red fox chased the black sheep."
    println("Message: $message")
    val shown = StringBuilder()
    for (word in message.trim().uppercase().split(' ')) {
        for (ch in word) {
            val code = morseCode[ch] ?: "?"
            shown.append(code).append(' ')
            for (symbol in code) {
                beep(FREQ, if (symbol == '-') 3 * UNIT_MS else UNIT_MS)
                beep(0, UNIT_MS)       // gap inside a letter (1E)
            }
            beep(0, 2 * UNIT_MS)       // gap between letters (3E in all)
        }
        beep(0, 4 * UNIT_MS)           // gap between words (7E in all)
        shown.append("   ")
    }
    println(shown)

    // RIFF/WAVE, PCM, 16-bit mono
    val data = audio.size * 2
    val b = ByteBuffer.allocate(44 + data).order(ByteOrder.LITTLE_ENDIAN)
    b.put("RIFF".toByteArray()).putInt(36 + data).put("WAVEfmt ".toByteArray()).putInt(16)
        .putShort(1).putShort(1).putInt(RATE).putInt(RATE * 2).putShort(2).putShort(16)
        .put("data".toByteArray()).putInt(data)
    for (s in audio) b.putShort(s)
    val wav = b.array()
    var sum = 0L
    for (x in wav) sum += x.toInt() and 255
    File("morse.wav").writeBytes(wav)
    println("Wrote morse.wav: ${wav.size} bytes, checksum $sum")
}
