// Rosetta Code: Morse code - https://rosettacode.org/wiki/Morse_code
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data: it keeps the Map of codes and the dot/dash/interval time units, but writes morse.wav (D32) instead of playing through a SourceDataLine. See ATTRIBUTION.md.
import java.io.ByteArrayOutputStream;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Map;

public class Main {
    static final int FREQUENCY = 1280;   // Frequency of the sound tone in Hertz
    static final int TIME = 50;          // Time unit in milliseconds
    static final int SAMPLE_RATE = 44100;

    static final String ASCII = "!\"$'()+,-./0123456789:;=?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]_";
    static final String[] CODES = {
        "---.", ".-..-.", "...-..-", ".----.", "-.--.", "-.--.-", ".-.-.", "--..--", "-....-", ".-.-.-", "-..-.",
        "-----", ".----", "..---", "...--", "....-", ".....", "-....", "--...", "---..", "----.",
        "---...", "-.-.-.", "-...-", "..--..", ".--.-.",
        ".-", "-...", "-.-.", "-..", ".", "..-.", "--.", "....", "..", ".---", "-.-", ".-..", "--",
        "-.", "---", ".--.", "--.-", ".-.", "...", "-", "..-", "...-", ".--", "-..-", "-.--", "--..",
        "-.--.", "-.--.-", "..--.-"
    };

    static final ByteArrayOutputStream audio = new ByteArrayOutputStream();

    // Integer-only samples (a triangle wave) so every language writes the same bytes.
    static void tone(int frequency, int durationMs) {
        int count = SAMPLE_RATE * durationMs / 1000;
        for (int i = 0; i < count; i++) {
            int s = 0;
            if (frequency != 0) {
                int p = i * frequency % SAMPLE_RATE;
                int q = p < 11025 ? p : p < 33075 ? 22050 - p : p - SAMPLE_RATE;
                s = 2 * q;
            }
            audio.write(s & 255);
            audio.write((s >> 8) & 255);
        }
    }

    public static void main(String[] args) throws Exception {
        Map<Character, String> morseCode = new java.util.HashMap<>();
        for (int i = 0; i < ASCII.length(); i++) morseCode.put(ASCII.charAt(i), CODES[i]);

        final int dot = 1;            // Time units taken for one dot
        final int dash = 3;           // Time units taken for one dash
        final int interval = 1;       // Time units interval between dots and dashes
        final int letterInterval = 2; // Extra time units after a letter (3 in all with the interval)
        final int wordInterval = 4;   // Extra time units after a word (7 in all)

        String message = "The red fox chased the black sheep.";
        System.out.println("Message: " + message);
        StringBuilder codes = new StringBuilder();
        for (String word : message.trim().toUpperCase().split(" ")) {
            for (char letter : word.toCharArray()) {
                String code = morseCode.getOrDefault(letter, "?");
                codes.append(code).append(' ');
                for (char dotDash : code.toCharArray()) {
                    tone(FREQUENCY, TIME * (dotDash == '-' ? dash : dot));
                    tone(0, TIME * interval);
                }
                tone(0, TIME * letterInterval);
            }
            tone(0, TIME * wordInterval);
            codes.append("   ");
        }
        System.out.println(codes);

        // RIFF/WAVE, PCM, 16-bit mono
        byte[] data = audio.toByteArray();
        ByteBuffer b = ByteBuffer.allocate(44 + data.length).order(ByteOrder.LITTLE_ENDIAN);
        b.put("RIFF".getBytes()).putInt(36 + data.length).put("WAVEfmt ".getBytes()).putInt(16)
         .putShort((short) 1).putShort((short) 1).putInt(SAMPLE_RATE).putInt(SAMPLE_RATE * 2)
         .putShort((short) 2).putShort((short) 16).put("data".getBytes()).putInt(data.length).put(data);
        byte[] wav = b.array();
        long sum = 0;
        for (byte x : wav) sum += x & 255;
        Files.write(Path.of("morse.wav"), wav);
        System.out.println("Wrote morse.wav: " + wav.length + " bytes, checksum " + sum);
    }
}
