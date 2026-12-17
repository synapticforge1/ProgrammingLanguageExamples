// Rosetta Code: Musical scale - https://rosettacode.org/wiki/Musical_scale
// Transliterated from main_py.py (the Rosetta Code Java solution plays the notes through javax.sound; D66 asks for a WAV file instead). Task text: GFDL 1.3. See ATTRIBUTION.md.
import java.io.IOException;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Locale;

public class Main {
    public static void main(String[] args) throws IOException {
        final int fs = 44100;
        final int noteSamples = 22050; // 500 ms
        final int fadeLen = 2205; // 50 ms
        String[] names = {"C4", "D4", "E4", "F4", "G4", "A4", "B4", "C5"};
        int[] semitones = {0, 2, 4, 5, 7, 9, 11, 12};

        int dataLen = names.length * noteSamples * 2;
        ByteBuffer buf = ByteBuffer.allocate(44 + dataLen).order(ByteOrder.LITTLE_ENDIAN);
        buf.put("RIFF".getBytes()).putInt(36 + dataLen);
        buf.put("WAVEfmt ".getBytes()).putInt(16);
        buf.putShort((short) 1).putShort((short) 1); // PCM, mono
        buf.putInt(fs).putInt(fs * 2).putShort((short) 2).putShort((short) 16);
        buf.put("data".getBytes()).putInt(dataLen);
        for (int k = 0; k < names.length; k++) {
            double freq = 440.0 * Math.pow(2.0, (semitones[k] - 9) / 12.0);
            System.out.println(names[k] + " " + String.format(Locale.ROOT, "%.2f", freq));
            for (int i = 0; i < noteSamples; i++) {
                double s = Math.sin(freq * ((double) i / fs) * 2 * Math.PI);
                if (i >= noteSamples - fadeLen) s *= 1.0 - (double) (i - (noteSamples - fadeLen)) / (fadeLen - 1);
                buf.putShort((short) (int) (s * 32767));
            }
        }
        String dir = System.getenv("EXAMPLE_BUILD_DIR");
        if (dir != null && !dir.isEmpty()) Files.write(Path.of(dir, "scale.wav"), buf.array());
        System.out.println("Samples: " + names.length * noteSamples);
        System.out.println("WAV bytes: " + buf.array().length);
    }
}
