// Original example from this collection (not a Rosetta Code task): TranspositionCipher
// Transliterated from main_py.py.
public class Main {
    static String encryptTransposition(int key, String message) {
        StringBuilder padded = new StringBuilder(message.replace(" ", ""));
        int rows = (padded.length() + key - 1) / key;
        while (padded.length() < rows * key) padded.append('X');
        StringBuilder ciphertext = new StringBuilder();
        for (int col = 0; col < key; col++)
            for (int row = 0; row < rows; row++)
                ciphertext.append(padded.charAt(col + row * key));
        return ciphertext.toString();
    }

    static String decryptTransposition(int key, String ciphertext) {
        int rows = (ciphertext.length() + key - 1) / key;
        char[] grid = new char[ciphertext.length()];
        int idx = 0;
        for (int col = 0; col < key; col++)
            for (int row = 0; row < rows; row++) {
                int index = col + row * key;
                if (idx < ciphertext.length()) grid[index] = ciphertext.charAt(idx++);
            }
        return new String(grid);
    }

    public static void main(String[] args) {
        int key = 4;
        String original = "MEETMEATTHEPARK";
        String encrypted = encryptTransposition(key, original);
        String decrypted = decryptTransposition(key, encrypted);
        System.out.println("Key:       " + key);
        System.out.println("Original:  " + original);
        System.out.println("Encrypted: " + encrypted);
        System.out.println("Decrypted: " + decrypted);
    }
}
