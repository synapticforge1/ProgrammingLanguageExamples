// Rosetta Code: Use another language to call a function - https://rosettacode.org/wiki/Use_another_language_to_call_a_function
// Based on the Rosetta Code Java solution (GFDL 1.3), with a main added to run as the Query process. See ATTRIBUTION.md.
// D37: host.c (the task's C main) calls Query by starting this program: it reads the buffer capacity as a decimal line on stdin and prints the string and a newline if it fits, nothing if not.
import java.io.PrintStream;
import java.util.Scanner;

public class Main {
    public static boolean call(byte[] data, int[] length)
        throws java.io.UnsupportedEncodingException {
        String message = "Here am I";
        byte[] mb = message.getBytes("utf-8");
        if (length[0] < mb.length)
            return false;
        length[0] = mb.length;
        System.arraycopy(mb, 0, data, 0, mb.length);
        return true;
    }

    public static void main(String[] args) throws Exception {
        Scanner in = new Scanner(System.in);
        if (!in.hasNextInt()) return;
        int[] length = { in.nextInt() };
        byte[] data = new byte[Math.max(length[0], 0)];
        if (call(data, length)) {
            PrintStream out = new PrintStream(System.out, true, "UTF-8");
            out.println(new String(data, 0, length[0], "UTF-8"));
        }
    }
}
