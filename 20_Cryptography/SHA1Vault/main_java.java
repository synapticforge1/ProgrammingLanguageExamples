// Original example from this collection (not a Rosetta Code task): SHA1Vault
// Transliterated from main_py.py.
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;

public class Main {
    // XOR each byte of data with the SHA-1 of the key, repeating the 20-byte mask.
    static byte[] sha1Xor(byte[] data, String key) throws Exception {
        byte[] mask = MessageDigest.getInstance("SHA-1").digest(key.getBytes(StandardCharsets.UTF_8));
        byte[] out = new byte[data.length];
        for (int i = 0; i < data.length; i++) out[i] = (byte) (data[i] ^ mask[i % mask.length]);
        return out;
    }

    public static void main(String[] args) throws Exception {
        String text = "Default Secret Message";
        String key = "standard-key";
        byte[] enc = sha1Xor(text.getBytes(StandardCharsets.UTF_8), key);
        byte[] dec = sha1Xor(enc, key);
        StringBuilder hex = new StringBuilder();
        for (byte b : enc) hex.append(String.format("%02x", b & 0xff));
        System.out.println("Message:   " + text);
        System.out.println("Encrypted: " + hex);
        System.out.println("Decrypted: " + new String(dec, StandardCharsets.UTF_8));
    }
}
