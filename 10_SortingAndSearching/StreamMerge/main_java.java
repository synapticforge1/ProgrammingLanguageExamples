// Rosetta Code: Stream merge - https://rosettacode.org/wiki/Stream_merge
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.Iterator;
import java.util.List;
import java.util.Objects;

public class Main {
    private static <T extends Comparable<T>> void merge2(Iterator<T> i1, Iterator<T> i2) {
        T a = null, b = null;

        while (i1.hasNext() || i2.hasNext()) {
            if (null == a && i1.hasNext()) {
                a = i1.next();
            }
            if (null == b && i2.hasNext()) {
                b = i2.next();
            }

            if (null != a) {
                if (null != b) {
                    if (a.compareTo(b) < 0) {
                        System.out.println(a);
                        a = null;
                    } else {
                        System.out.println(b);
                        b = null;
                    }
                } else {
                    System.out.println(a);
                    a = null;
                }
            } else if (null != b) {
                System.out.println(b);
                b = null;
            }
        }

        if (null != a) {
            System.out.println(a);
        }
        if (null != b) {
            System.out.println(b);
        }
    }

    @SuppressWarnings("unchecked")
    @SafeVarargs
    private static <T extends Comparable<T>> void mergeN(Iterator<T>... iter) {
        Objects.requireNonNull(iter);
        if (iter.length == 0) {
            throw new IllegalArgumentException("Must have at least one iterator");
        }

        Object[] pa = new Object[iter.length];
        boolean done;

        do {
            done = true;

            for (int i = 0; i < iter.length; i++) {
                Iterator<T> t = iter[i];
                if (null == pa[i] && t.hasNext()) {
                    pa[i] = t.next();
                }
            }

            T min = null;
            int idx = -1;
            for (int i = 0; i < pa.length; ++i) {
                T t = (T) pa[i];
                if (null != t) {
                    if (null == min) {
                        min = t;
                        idx = i;
                        done = false;
                    } else if (t.compareTo(min) < 0) {
                        min = t;
                        idx = i;
                        done = false;
                    }
                }
            }
            if (idx != -1) {
                System.out.println(min);
                pa[idx] = null;
            }
        } while (!done);
    }

    public static void main(String[] args) {
        List<String> l1 = List.of("ant", "cat", "emu", "hen");
        List<String> l2 = List.of("bee", "cat", "dog", "hen", "owl");
        List<String> l3 = List.of("ape", "bat", "dog", "fox", "yak");

        mergeN(l1.iterator(), l2.iterator(), l3.iterator());
        System.out.flush();
    }
}
