// Rosetta Code: Parallel brute force - https://rosettacode.org/wiki/Parallel_brute_force
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.security.MessageDigest;
import java.util.Arrays;
import java.util.HexFormat;
import java.util.List;
import java.util.ArrayList;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;

public class Main {
    public static void main(String[] args) throws Exception {
        String[] hashes = {
            "1115dd800feaacefdf481f1f9070374a2a81e27880f187396db67958b207cbad",
            "3a7bd3e2360a3d29eea436fcfb7e44c735d117c42d1c1835420b6b9942dd4f1b",
            "74e1bb62f8dabb8125a58852b63bdf6eaef667cb56ac7f7cdba6d7305c50a22f"};
        byte[][] digests = new byte[hashes.length][];
        for (int i = 0; i < hashes.length; ++i)
            digests[i] = HexFormat.of().parseHex(hashes[i]);
        // found[m] is the password for hash m; each slot is written by at most one thread.
        String[] found = new String[hashes.length];

        // One task per first letter, on a pool with one thread per processor.
        ExecutorService svc = Executors.newFixedThreadPool(Runtime.getRuntime().availableProcessors());
        List<Future<?>> tasks = new ArrayList<>();
        for (int i = 0; i < 26; ++i) {
            final byte first = (byte) (97 + i);
            tasks.add(svc.submit(() -> {
                try {
                    MessageDigest md = MessageDigest.getInstance("SHA-256");
                    byte[] passwd = new byte[5];
                    Arrays.fill(passwd, (byte) 97);
                    passwd[0] = first;
                    do {
                        byte[] digest = md.digest(passwd);
                        for (int m = 0; m < digests.length; ++m)
                            if (Arrays.equals(digest, digests[m]))
                                found[m] = new String(passwd);
                    } while (nextPassword(passwd, 1));
                } catch (Exception e) {
                    throw new RuntimeException(e);
                }
            }));
        }
        for (Future<?> task : tasks)
            task.get();
        svc.shutdown();

        // Print in the task's hash order, not in the order the threads finish.
        for (int m = 0; m < hashes.length; ++m)
            if (found[m] != null)
                System.out.println(found[m] + " => " + hashes[m]);
    }

    private static boolean nextPassword(byte[] passwd, int start) {
        for (int i = passwd.length - 1; i >= start; --i) {
            if (passwd[i] < 122) {
                ++passwd[i];
                return true;
            }
            passwd[i] = 97;
        }
        return false;
    }
}
