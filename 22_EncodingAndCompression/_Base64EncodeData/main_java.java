// Rosetta Code: Base64 encode data - https://rosettacode.org/wiki/Base64_encode_data
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data (the saved rsc/favicon.ico, one unwrapped line instead of 76-column lines). See ATTRIBUTION.md.
import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.util.Arrays;

public class Main {

    private static final char[] alpha = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/".toCharArray();

    static String base64(InputStream is) throws IOException {
        StringBuilder sb = new StringBuilder();

        while (true) {
            int c0 = is.read();
            if (c0 == -1)
                break;
            int c1 = is.read();
            int c2 = is.read();

            int block = ((c0 & 0xFF) << 16) | ((Math.max(c1, 0) & 0xFF) << 8) | (Math.max(c2, 0) & 0xFF);

            sb.append(alpha[block >> 18 & 63]);
            sb.append(alpha[block >> 12 & 63]);
            sb.append(c1 == -1 ? '=' : alpha[block >> 6 & 63]);
            sb.append(c2 == -1 ? '=' : alpha[block & 63]);
        }

        return sb.toString();
    }

    private static void assertBase64(String expected, byte[] bytes) throws IOException {
        String actual = base64(new java.io.ByteArrayInputStream(bytes));
        if (!actual.equals(expected)) {
            throw new IllegalStateException(String.format("Expected %s for %s, but got %s.",
                    expected, Arrays.toString(bytes), actual));
        }
    }

    private static void testBase64() throws IOException {
        assertBase64("", new byte[]{});
        assertBase64("AA==", new byte[]{0});
        assertBase64("AAA=", new byte[]{0, 0});
        assertBase64("AAAA", new byte[]{0, 0, 0});
        assertBase64("AAAAAA==", new byte[]{0, 0, 0, 0});
        assertBase64("/w==", new byte[]{-1});
        assertBase64("//8=", new byte[]{-1, -1});
        assertBase64("////", new byte[]{-1, -1, -1});
        assertBase64("/////w==", new byte[]{-1, -1, -1, -1});
    }

    public static void main(String[] args) throws IOException {
        testBase64();

        try (InputStream is = new java.io.BufferedInputStream(new FileInputStream("rsc/favicon.ico"))) {
            System.out.println(base64(is));
        }
    }
}
