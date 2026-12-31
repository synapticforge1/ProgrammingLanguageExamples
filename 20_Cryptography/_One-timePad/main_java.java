// Rosetta Code: One-time pad - https://rosettacode.org/wiki/One-time_pad
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import java.util.ArrayList;
import java.util.List;

public class Main {
    static final String PAD = "rsc/pad.1tp"; // the task's Wikipedia example pad (never changed)
    static final String COPY = "otp_demo.1tp"; // temporary working copy, deleted at the end
    static final String MESSAGE = "SEND MORE MONEY TO THE OLD MILL AT NOON";

    // Keep only the letters A-Z (whitespace and the '-' used mark are ignored).
    static String letters(String s) {
        StringBuilder sb = new StringBuilder();
        for (char c : s.toUpperCase().toCharArray()) {
            if (c >= 'A' && c <= 'Z') sb.append(c);
        }
        return sb.toString();
    }

    // Vigenere-style letter addition (as in the RC solution): sign +1 encrypts, -1 decrypts.
    static String shift(String text, String key, int sign) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < text.length(); i++) {
            int v = (text.charAt(i) - 65 + sign * (key.charAt(i) - 65) + 26) % 26;
            sb.append((char) (v + 65));
        }
        return sb.toString();
    }

    static List<String> readLines(String name) throws IOException {
        return new ArrayList<>(Files.readAllLines(Path.of(name)));
    }

    static void writeLines(String name, List<String> lines) throws IOException {
        Files.writeString(Path.of(name), String.join("\n", lines) + "\n");
    }

    // Use the next unused pad line: return its index and mark it used with '-'.
    static int useKey(List<String> lines) {
        for (int i = 0; i < lines.size(); i++) {
            if (lines.get(i).startsWith(" ")) {
                lines.set(i, "-" + lines.get(i).substring(1));
                return i;
            }
        }
        throw new IllegalStateException("pad is all used up");
    }

    public static void main(String[] args) throws IOException {
        Files.copy(Path.of(PAD), Path.of(COPY), StandardCopyOption.REPLACE_EXISTING);
        List<String> lines = readLines(COPY);
        long used = lines.stream().filter(l -> l.startsWith("-")).count();
        System.out.println("Pad copy " + COPY + ": " + lines.size() + " lines, " + used + " used");

        String plain = letters(MESSAGE);
        System.out.println("Message    : " + MESSAGE);
        System.out.println("Plaintext  : " + plain);

        int idx = useKey(lines);
        String key = letters(lines.get(idx)).substring(0, plain.length());
        System.out.println("Pad line   : " + (idx + 1));
        System.out.println("Key letters: " + key);
        String cipher = shift(plain, key, 1);
        System.out.println("Ciphertext : " + cipher);
        writeLines(COPY, lines);

        System.out.println("Pad copy after encryption:");
        for (String line : readLines(COPY)) System.out.println(line.stripTrailing());

        // The receiver's side: the same pad line, now marked used, decrypts the message.
        lines = readLines(COPY);
        key = letters(lines.get(idx)).substring(0, cipher.length());
        System.out.println("Decrypted  : " + shift(cipher, key, -1));

        Files.delete(Path.of(COPY));
        System.out.println("Pad copy deleted.");
    }
}
