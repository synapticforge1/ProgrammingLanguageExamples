// Rosetta Code: RSA code - https://rosettacode.org/wiki/RSA_code
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.math.BigInteger;
import java.nio.charset.Charset;
import java.nio.charset.StandardCharsets;

public class Main {
    static void show(String label, Object value) {
        System.out.println(String.format("%-24s %s", label, value));
    }

    public static void main(String[] args) {
        BigInteger n = new BigInteger("9516311845790656153499716760847001433441357");
        BigInteger e = new BigInteger("65537");
        BigInteger d = new BigInteger("5617843187844953170308463622230283376298685");
        Charset c = StandardCharsets.UTF_8;
        String plainText = "Rosetta Code!";
        show("message", plainText);
        byte[] bytes = plainText.getBytes(c);
        StringBuilder hex = new StringBuilder();
        for (byte b : bytes) hex.append(String.format("%02x", b));
        show("hex data", "b'" + hex + "'");
        BigInteger plainNum = new BigInteger(bytes);
        show("plain text integer", plainNum);
        if (plainNum.compareTo(n) > 0) {
            System.out.println("Plaintext is too long");
            return;
        }
        BigInteger enc = plainNum.modPow(e, n);
        show("encrypted text integer", enc);
        BigInteger dec = enc.modPow(d, n);
        show("decrypted text integer", dec);
        String decText = new String(dec.toByteArray(), c);
        show("message", decText);
    }
}
