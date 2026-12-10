// Original example from this collection (not a Rosetta Code task): miniMiner
// Transliterated from main_py.py.
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.HexFormat;

public class Main {
    static long mine(String text, String difficulty, long startNonce, long stepBy, long limit) throws Exception {
        MessageDigest sha = MessageDigest.getInstance("SHA-256");
        HexFormat hex = HexFormat.of();
        long nonce = startNonce;
        while (nonce < limit) {
            // Create the input string: "Rosetta code" + nonce
            String input = text + nonce;

            // Double SHA-256: the second hash is of the raw bytes of the first
            byte[] firstPass = sha.digest(input.getBytes(StandardCharsets.UTF_8));
            String finalHash = hex.formatHex(sha.digest(firstPass));

            if (finalHash.startsWith(difficulty)) {
                return nonce;
            }

            nonce += stepBy;
        }
        return -1;
    }

    public static void main(String[] args) throws Exception {
        String text = "Rosetta code";
        String difficulty = "000000";
        long rangeLimit = 13000000;

        // PASS 1: EVEN
        System.out.println("Starting PASS 1: Even numbers only...");
        long result = mine(text, difficulty, 0, 2, rangeLimit);
        if (result >= 0) {
            System.out.println("Success! Found in Even Pass. Nonce: " + result);
            return;
        }

        // PASS 2: ODD
        System.out.println("Even Pass failed. Starting PASS 2: Odd numbers only...");
        result = mine(text, difficulty, 1, 2, rangeLimit);
        if (result >= 0) {
            System.out.println("Success! Found in Odd Pass. Nonce: " + result);
            return;
        }

        System.out.println("No hash found within the range 0-" + rangeLimit);
    }
}
