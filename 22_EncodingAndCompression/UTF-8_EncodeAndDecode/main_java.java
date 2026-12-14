// Rosetta Code: UTF-8 encode and decode - https://rosettacode.org/wiki/UTF-8_encode_and_decode
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.io.FileDescriptor;
import java.io.FileOutputStream;
import java.io.PrintStream;
import java.nio.charset.StandardCharsets;
import java.util.Formatter;

public class Main {

    public static byte[] utf8encode(int codepoint) {
        return new String(new int[]{codepoint}, 0, 1).getBytes(StandardCharsets.UTF_8);
    }

    public static int utf8decode(byte[] bytes) {
        return new String(bytes, StandardCharsets.UTF_8).codePointAt(0);
    }

    public static void main(String[] args) throws Exception {
        // write the UTF-8 bytes whatever the console code page is
        PrintStream out = new PrintStream(new FileOutputStream(FileDescriptor.out), true, "UTF-8");
        out.println("Char  Name                                 Unicode  UTF-8         Decoded");

        for (int codepoint : new int[]{0x0041, 0x00F6, 0x0416, 0x20AC, 0x1D11E}) {
            byte[] encoded = utf8encode(codepoint);
            Formatter formatter = new Formatter();
            for (byte b : encoded) {
                formatter.format("%02X ", b);
            }
            String encodedHex = formatter.toString().trim();
            int decoded = utf8decode(encoded);
            // pad by code points (%-5c would count UTF-16 units)
            int n = codepoint <= 0xFFFF ? 4 : 5;
            int m = decoded <= 0xFFFF ? 12 : 11;
            out.printf("%s%s  %-35s  U+%05X  %-" + m + "s  %s%n",
                    new String(Character.toChars(codepoint)), " ".repeat(n - 1),
                    Character.getName(codepoint), codepoint, encodedHex,
                    new String(Character.toChars(decoded)));
        }
    }
}
