// Rosetta Code: Test a function - https://rosettacode.org/wiki/Test_a_function
// Adapted from the Rosetta Code Java solution (GFDL 1.3), updated to run as one program with plain asserts instead of JUnit (D14). See ATTRIBUTION.md. The test data is main_py.py's.
public class Main {
    static boolean pali(String s) {
        return new StringBuilder(s).reverse().toString().equals(s);
    }

    static boolean rPali(String s) {
        if (s.length() <= 1) return true;
        if (s.charAt(0) != s.charAt(s.length() - 1)) return false;
        return rPali(s.substring(1, s.length() - 1));
    }

    static void assertTrue(boolean b) { if (!b) throw new AssertionError("expected true"); }
    static void assertFalse(boolean b) { if (b) throw new AssertionError("expected false"); }

    /**
     * Test the pali(...) method.
     */
    public static void testNonrecursivePali() {
        assertTrue(pali(""));
        assertTrue(pali("a"));
        assertTrue(pali("aa"));
        assertFalse(pali("baa"));
        assertTrue(pali("baab"));
        assertTrue(pali("ba_ab"));
        assertFalse(pali("ba_ ab"));
        assertTrue(pali("ba _ ab"));
        assertFalse(pali("abab"));
        String x = "ab".repeat(1 << 15);
        assertTrue(x.length() == 65536);
        String longPalindrome = x + new StringBuilder(x).reverse();
        assertTrue(pali(longPalindrome));
        assertTrue(longPalindrome.length() == 131072);
    }

    /**
     * Test the rPali(...) method.
     */
    public static void testRecursivePali() {
        assertTrue(rPali(""));
        assertTrue(rPali("a"));
        assertTrue(rPali("aa"));
        assertFalse(rPali("baa"));
        assertTrue(rPali("baab"));
        assertTrue(rPali("ba_ab"));
        assertFalse(rPali("ba_ ab"));
        assertTrue(rPali("ba _ ab"));
        assertFalse(rPali("abab"));
    }

    public static void main(String[] args) {
        testNonrecursivePali();
        testRecursivePali();
        System.out.println("All tests passed!");
    }
}
